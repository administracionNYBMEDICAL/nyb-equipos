import { pingDatabase } from "@/lib/data";

// "Despertador" diario (vercel.json → crons): hace una consulta real a la base para que
// Supabase (plan Free) no pause el proyecto por inactividad. Pausa tras 1 semana sin actividad.
// Si se carga CRON_SECRET en Vercel, solo responde al cron de Vercel.
export const dynamic = "force-dynamic";

export async function GET(req: Request) {
  const secret = process.env.CRON_SECRET;
  if (secret && req.headers.get("authorization") !== `Bearer ${secret}`) {
    return new Response("No autorizado", { status: 401 });
  }
  try {
    await pingDatabase();
    return Response.json({ ok: true, at: new Date().toISOString() }, { headers: { "Cache-Control": "no-store" } });
  } catch (e) {
    console.error("keepalive: la base no respondió", e);
    return Response.json({ ok: false }, { status: 503, headers: { "Cache-Control": "no-store" } });
  }
}
