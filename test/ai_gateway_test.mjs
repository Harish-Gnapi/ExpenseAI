import assert from 'node:assert/strict';
let handler;
const env={SUPABASE_URL:'https://test.invalid',SUPABASE_ANON_KEY:'public',GEMINI_API_KEY:'server-secret',GEMINI_MODEL:'test-model'};
globalThis.Deno={env:{get:(key)=>env[key]},serve:(fn)=>{handler=fn;}};
await import('../supabase/functions/ai-gateway/index.ts');
let quota=true, calls=0;
globalThis.fetch=async (url,options)=>{
  calls++;
  if(url.endsWith('/auth/v1/user')) return Response.json({id:'synthetic'});
  if(url.endsWith('/rpc/consume_ai_quota')) return Response.json(quota);
  assert.equal(options.headers['x-goog-api-key'],'server-secret');
  return Response.json({candidates:[{content:{parts:[{text:'Suggestion only'}]}}]});
};
const req=(body,auth=true)=>new Request('https://test.invalid',{method:'POST',headers:{
  'content-type':'application/json',...(auth?{authorization:'Bearer synthetic'}:{})},body:JSON.stringify(body)});
assert.equal((await handler(req({prompt:'hello'},false))).status,401);
assert.equal(calls,0);
assert.equal((await handler(req({prompt:''}))).status,400);
assert.equal((await handler(req({prompt:'scan',image:'abc',mime_type:'text/plain'}))).status,400);
quota=false;
assert.equal((await handler(req({prompt:'hello'}))).status,429);
quota=true;
const result=await handler(req({prompt:'hello'}));
assert.deepEqual(await result.json(),{text:'Suggestion only'});
delete env.GEMINI_API_KEY;
assert.equal((await handler(req({prompt:'hello'}))).status,503);
console.log('AI gateway checks passed: auth, input validation, rate limit, secret isolation and unavailable configuration.');
