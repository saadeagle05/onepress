import { createHash } from "node:crypto";

import { getAuth } from "firebase-admin/auth";
import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { HttpsError, type CallableRequest } from "firebase-functions/v2/https";

/** Admin roles, stored as the `role` custom claim. Same list as the rules. */
export const ROLES = ["owner", "manager", "editor", "support", "viewer"] as const;
export type Role = (typeof ROLES)[number];

export const EDITORS: Role[] = ["owner", "manager", "editor"];
export const MANAGERS: Role[] = ["owner", "manager"];
export const SUPPORT: Role[] = ["owner", "manager", "support"];
export const ANY_ADMIN: Role[] = [...ROLES];

export const db = () => getFirestore();
export const auth = () => getAuth();

export const isRole = (v: unknown): v is Role =>
  typeof v === "string" && (ROLES as readonly string[]).includes(v);

/**
 * The caller's uid and role, if they may use an admin function needing one
 * of [roles]. Checks the same things as `adminOk()` in firestore.rules: a
 * role, no lock, and MFA for owners and managers.
 */
export function requireRole(
  request: CallableRequest<unknown>,
  roles: Role[],
): { uid: string; role: Role; email: string } {
  const token = request.auth?.token;
  if (!request.auth || !token) {
    throw new HttpsError("unauthenticated", "Sign in first.");
  }
  const role = token.role;
  if (!isRole(role) || !roles.includes(role)) {
    throw new HttpsError("permission-denied", "Your role doesn't allow this.");
  }
  const now = Date.now();
  if (typeof token.lockedUntil === "number" && token.lockedUntil > now) {
    throw new HttpsError("permission-denied", "Account locked.");
  }
  if (role === "owner" || role === "manager") {
    const mfa = (token.firebase as { sign_in_second_factor?: string } | undefined)
      ?.sign_in_second_factor;
    const grace = typeof token.mfaGraceUntil === "number" && token.mfaGraceUntil > now;
    if (!mfa && !grace) {
      throw new HttpsError("permission-denied", "Sign in with two-step verification.");
    }
  }
  return { uid: request.auth.uid, role, email: String(token.email ?? "") };
}

/**
 * The visitor's country from the request, when the hosting adds one
 * (Cloudflare `cf-ipcountry`, Google load balancer `x-client-geo-location`
 * / App Engine `x-appengine-country`). Plain Cloud Functions don't add
 * any, so this is often "".
 */
export function requestCountry(req: { headers?: Record<string, unknown> } | undefined): string {
  const h = req?.headers ?? {};
  for (const key of ["cf-ipcountry", "x-appengine-country", "x-country-code", "x-client-geo-location"]) {
    const v = h[key];
    if (typeof v === "string" && v && v !== "ZZ" && v !== "XX") {
      return v.split(",")[0].trim().slice(0, 8).toUpperCase();
    }
  }
  return "";
}

/** A short, non-reversible id for an email (lock and failure records). */
export const emailKey = (email: string) =>
  createHash("sha256").update(email.trim().toLowerCase()).digest("hex").slice(0, 32);

/** `o***@gmail.com`: enough to recognise, without storing the address. */
export function maskEmail(email: string): string {
  const [name, domain] = email.trim().toLowerCase().split("@");
  if (!domain) return "***";
  return `${name.slice(0, 1)}***@${domain}`;
}

/** Copy of [data] small enough for an audit entry. */
export function trimForAudit(data: unknown, depth = 0): unknown {
  if (data === null || data === undefined) return null;
  if (typeof data === "string") return data.length > 500 ? `${data.slice(0, 500)}…` : data;
  if (typeof data !== "object") return data;
  if (depth > 3) return "…";
  if (Array.isArray(data)) return data.slice(0, 30).map((v) => trimForAudit(v, depth + 1));
  if ("toDate" in (data as object) && typeof (data as { toDate: unknown }).toDate === "function") {
    return (data as { toDate: () => Date }).toDate().toISOString();
  }
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(data as Record<string, unknown>).slice(0, 60)) {
    out[k] = trimForAudit(v, depth + 1);
  }
  return out;
}

export interface AuditEntry {
  by: string;
  byEmail?: string;
  action: string;
  target: string;
  before?: unknown;
  after?: unknown;
  country?: string;
}

/** Adds an entry to the audit log (`audit`). Never throws. */
export async function audit(entry: AuditEntry): Promise<void> {
  try {
    let { byEmail, country } = entry;
    if ((!byEmail || country === undefined) && entry.by && entry.by !== "system") {
      const admin = await db().collection("admins").doc(entry.by).get();
      byEmail ??= admin.get("email") ?? "";
      country ??= admin.get("lastCountry") ?? "";
    }
    await db().collection("audit").add({
      by: entry.by,
      byEmail: byEmail ?? "",
      action: entry.action,
      target: entry.target,
      before: trimForAudit(entry.before ?? null),
      after: trimForAudit(entry.after ?? null),
      country: country ?? "",
      at: FieldValue.serverTimestamp(),
    });
  } catch (e) {
    console.error("audit failed", e);
  }
}

/** `yyyy-MM-dd` in Istanbul time. */
export function dayKey(d: Date): string {
  const ist = new Date(d.getTime() + 3 * 3600 * 1000);
  return ist.toISOString().slice(0, 10);
}

/** Midnight Istanbul time for the day [key], as a Date. */
export function dayStart(key: string): Date {
  return new Date(`${key}T00:00:00+03:00`);
}
