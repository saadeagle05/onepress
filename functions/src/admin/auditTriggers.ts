import {
  onDocumentWrittenWithAuthContext,
  type FirestoreAuthEvent,
} from "firebase-functions/v2/firestore";
import type { Change, DocumentSnapshot } from "firebase-functions/v2/firestore";

import { audit } from "./common.js";

/**
 * Writes an audit entry for every change an admin makes directly in
 * Firestore (products, content, settings…): who (from the event's auth
 * context, which can't be faked), what, before/after (changed fields only),
 * when, and the admin's country from their last sign-in. Changes made by
 * functions themselves are logged where they happen.
 */
const AUDITED = [
  "products",
  "productDrafts",
  "collections",
  "brands",
  "catalog",
  "content",
  "pages",
  "translations",
  "coupons",
  "campaigns",
  "settings",
  "stores",
  "earnings",
  "supportMessages",
  "newsletter",
  "userNotes",
] as const;

function changed(before: Record<string, unknown> | undefined, after: Record<string, unknown> | undefined) {
  if (!before || !after) return { before: before ?? null, after: after ?? null };
  const b: Record<string, unknown> = {};
  const a: Record<string, unknown> = {};
  for (const k of new Set([...Object.keys(before), ...Object.keys(after)])) {
    if (k === "updatedAt" || k === "updatedBy") continue;
    if (JSON.stringify(before[k]) !== JSON.stringify(after[k])) {
      b[k] = before[k] ?? null;
      a[k] = after[k] ?? null;
    }
  }
  return { before: b, after: a };
}

async function record(
  collection: string,
  event: FirestoreAuthEvent<Change<DocumentSnapshot> | undefined, { docId: string }>,
) {
  // Writes by the Admin SDK ("system") are our own functions: they log
  // themselves. Anonymous writes are shoppers adding analytics.
  if (!event.authId || event.authType === "system") return;
  const before = event.data?.before.exists ? event.data.before.data() : undefined;
  const after = event.data?.after.exists ? event.data.after.data() : undefined;
  // Shoppers creating a contact message or newsletter sign-up aren't admin
  // actions.
  if (!before && (collection === "supportMessages" || collection === "newsletter")) return;
  const action = !before ? "create" : !after ? "delete" : "update";
  const diff = changed(before, after);
  await audit({
    by: event.authId,
    action: `${collection}.${action}`,
    target: `${collection}/${event.params.docId}`,
    before: diff.before,
    after: diff.after,
  });
}

const triggers = Object.fromEntries(
  AUDITED.map((collection) => [
    `audit_${collection}`,
    onDocumentWrittenWithAuthContext(
      { document: `${collection}/{docId}`, region: "europe-west1" },
      (event) => record(collection, event),
    ),
  ]),
);

export const {
  audit_products,
  audit_productDrafts,
  audit_collections,
  audit_brands,
  audit_catalog,
  audit_content,
  audit_pages,
  audit_translations,
  audit_coupons,
  audit_campaigns,
  audit_settings,
  audit_stores,
  audit_earnings,
  audit_supportMessages,
  audit_newsletter,
  audit_userNotes,
} = triggers;
