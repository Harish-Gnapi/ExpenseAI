// No financial writes. All responses are suggestions requiring user review.
const reply = (status: number, data: unknown) => new Response(JSON.stringify(data), {
  status, headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' },
});

Deno.serve(async (req: Request) => {
  if (req.method !== 'POST') return reply(405, {error: 'method_not_allowed'});
  const authorization = req.headers.get('authorization') ?? '';
  if (!authorization.startsWith('Bearer ')) return reply(401, {error: 'sign_in_required'});
  const base = Deno.env.get('SUPABASE_URL');
  const anon = Deno.env.get('SUPABASE_ANON_KEY');
  const key = Deno.env.get('GEMINI_API_KEY');
  const model = Deno.env.get('GEMINI_MODEL');
  if (!base || !anon || !key || !model || !/^[a-zA-Z0-9.-]+$/.test(model)) {
    return reply(503, {error: 'unavailable'});
  }
  try {
    const headers = {authorization, apikey: anon, 'Content-Type': 'application/json'};
    const user = await fetch(`${base}/auth/v1/user`, {headers, signal: AbortSignal.timeout(5000)});
    if (!user.ok) return reply(401, {error: 'sign_in_required'});
    const reader = req.body?.getReader();
    if (!reader) return reply(400, {error: 'invalid_request'});
    const chunks: Uint8Array[] = [];
    let size = 0;
    while (true) {
      const {done,value} = await reader.read();
      if (done) break;
      size += value.length;
      if (size > 6_000_000) { await reader.cancel(); return reply(413,{error:'request_too_large'}); }
      chunks.push(value);
    }
    const body = new Uint8Array(size);
    let offset=0;
    for (const chunk of chunks) {body.set(chunk,offset); offset+=chunk.length;}
    const input=JSON.parse(new TextDecoder().decode(body));
    if (typeof input.prompt !== 'string' || input.prompt.length < 1 || input.prompt.length > 20000) {
      return reply(400,{error:'invalid_prompt'});
    }
    const parts: unknown[] = [{text:input.prompt}];
    if (input.image != null) {
      if (!['image/jpeg','image/png','image/webp'].includes(input.mime_type) ||
          typeof input.image !== 'string' || !/^[A-Za-z0-9+/]*={0,2}$/.test(input.image)) {
        return reply(400,{error:'invalid_image'});
      }
      parts.push({inline_data:{mime_type:input.mime_type,data:input.image}});
    }
    const quota = await fetch(`${base}/rest/v1/rpc/consume_ai_quota`, {
      method:'POST',headers,body:'{}',signal:AbortSignal.timeout(5000),
    });
    if (!quota.ok) return reply(503,{error:'unavailable'});
    if (await quota.json() !== true) return reply(429,{error:'rate_limited'});
    const result=await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`, {
      method:'POST',headers:{'Content-Type':'application/json','x-goog-api-key':key},
      body:JSON.stringify({contents:[{role:'user',parts}],generationConfig:{maxOutputTokens:2048}}),
      signal:AbortSignal.timeout(20000),
    });
    if (!result.ok) return reply(503,{error:'unavailable'});
    const data=await result.json();
    const text=(data.candidates?.[0]?.content?.parts ?? [])
      .filter((part:{text?:unknown})=>typeof part.text==='string')
      .map((part:{text:string})=>part.text).join('');
    return reply(200,{text});
  } catch (_) {
    return reply(503,{error:'unavailable'});
  }
});
