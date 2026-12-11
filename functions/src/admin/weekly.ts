import { onSchedule } from "firebase-functions/v2/scheduler";

import { dayKey, db } from "./common.js";

/**
 * Monday 08:00 (Istanbul): a summary of the last 7 days for the owner, if
 * switched on in Settings (settings/private `weeklyEmail`, `weeklyEmailTo`).
 * Sent through the "Trigger Email from Firestore" extension, which mails
 * every document added to `mail` (install it once; see the README).
 */
export const weeklySummary = onSchedule(
  { schedule: "every monday 08:00", timeZone: "Europe/Istanbul", region: "europe-west1" },
  async () => {
    const settings = (await db().collection("settings").doc("private").get()).data() ?? {};
    if (settings.weeklyEmail !== true || typeof settings.weeklyEmailTo !== "string") return;
    const days: string[] = [];
    for (let i = 1; i <= 7; i++) days.push(dayKey(new Date(Date.now() - i * 86400000)));
    const docs = await db().getAll(...days.map((d) => db().collection("statsDaily").doc(d)));
    const sum = (k: string) => docs.reduce((t, d) => t + (Number(d.get(k)) || 0), 0);
    const stores: Record<string, number> = {};
    for (const d of docs) {
      for (const [s, n] of Object.entries((d.get("clicksByStore") ?? {}) as Record<string, number>)) {
        stores[s] = (stores[s] ?? 0) + n;
      }
    }
    const rows = [
      ["Visitors", sum("visitors")],
      ["New sign-ups", sum("signups")],
      ["Buy clicks", sum("clicks")],
      ...Object.entries(stores).map(([s, n]) => [`  ${s}`, n]),
      ["Searches", sum("searches")],
      ["Estimated earnings (₺)", Math.round(sum("estimatedEarnings"))],
    ];
    await db().collection("mail").add({
      to: settings.weeklyEmailTo,
      message: {
        subject: `OnePress weekly summary ${days[6]} – ${days[0]}`,
        text: rows.map(([k, v]) => `${k}: ${v}`).join("\n"),
        html: `<h2>OnePress, last 7 days</h2><table>${rows
          .map(([k, v]) => `<tr><td>${k}</td><td style="text-align:right"><b>${v}</b></td></tr>`)
          .join("")}</table>`,
      },
    });
  },
);
