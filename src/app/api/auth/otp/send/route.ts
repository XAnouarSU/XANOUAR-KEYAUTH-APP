import { NextRequest, NextResponse } from "next/server";
import crypto from "node:crypto";
import { query, getRequestIp } from "@/lib/db";
import { sendTelegramText } from "@/lib/telegram";
import { checkRateLimit } from "@/lib/rate-limit";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

function normalizePhone(value: string): string {
  return value.replace(/[^\d+]/g, "").replace(/^\+?00/, "").replace(/^\+/, "");
}

export async function POST(request: NextRequest) {
  const botToken = (process.env.TELEGRAM_BOT_TOKEN ?? "").trim();
  const adminTelegramId = (process.env.ADMIN_TELEGRAM_ID ?? "").trim();
  const expected = (process.env.ADMIN_PHONE_NUMBER ?? "").trim();

  if (!botToken || !adminTelegramId || !expected) {
    return NextResponse.json({ ok: false, error: "OTP is not configured on this server." }, { status: 503 });
  }

  const ip = getRequestIp(request.headers.get("x-forwarded-for"), request.headers.get("x-real-ip"));
  try {
    const limit = await checkRateLimit("otp-send", ip || "unknown", 3, 60);
    if (limit.limited) {
      return NextResponse.json({ ok: false, error: "Too many codes requested. Try again shortly." }, { status: 429 });
    }
  } catch {
    return NextResponse.json({ ok: false, error: "Server error." }, { status: 500 });
  }

  let body: any;
  try {
    body = await request.json();
  } catch {
    return NextResponse.json({ ok: false, error: "Invalid JSON." }, { status: 400 });
  }

  const phone = typeof body?.phone === "string" ? body.phone.trim() : "";
  if (!phone) return NextResponse.json({ ok: false, error: "Phone number is required." }, { status: 400 });

  if (normalizePhone(phone) !== normalizePhone(expected)) {
    await sendTelegramText(`⚠️ <b>XANOUAR KEYAUTH</b> — rejected OTP request for "${phone}" from ${ip}.`);
    return NextResponse.json({ ok: false, error: "Phone number does not match this account." }, { status: 403 });
  }

  const code = String(crypto.randomInt(100000, 999999));
  const codeHash = crypto.createHash("sha256").update(code).digest("hex");
  const id = crypto.randomUUID();

  try {
    await query(
      "INSERT INTO phone_otp (id, phone, code_hash, expires_at) VALUES ($1, $2, $3, NOW() + INTERVAL '5 minutes')",
      [id, phone, codeHash],
    );
  } catch {
    return NextResponse.json({ ok: false, error: "Database error — apply sql/schema.sql." }, { status: 500 });
  }

  const sent = await sendTelegramText(
    `🔑 <b>XANOUAR KEYAUTH</b> — Login code\n\n` +
      `Your code: <code>${code}</code>\n` +
      `Expires in 5 minutes.\n\n` +
      `If you did not request this code, change your bot token immediately.`,
  );

  if (!sent) {
    await query("DELETE FROM phone_otp WHERE id = $1", [id]);
    return NextResponse.json({ ok: false, error: "Telegram rejected the message. Press /start with the bot first." }, { status: 502 });
  }

  return NextResponse.json({ ok: true, requestId: id }, { headers: { "Cache-Control": "no-store" } });
}
