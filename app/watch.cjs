// Status vocabulary adapted from Avneesh-Pratihast/Pets. See THIRD_PARTY.txt.
const fs = require('node:fs/promises')
const path = require('node:path')
function classify(step) {
  if (step?.status === 'ERROR') return 'ERROR'
  const name = step?.tool_calls?.[0]?.name
  if (name === 'ask_question') return 'WAITING'
  if (name) return /^(view|read|list|grep|find|search)/.test(name) ? 'THINKING' : 'CODING'
  if (step?.type === 'PLANNER_RESPONSE' && step.status === 'DONE') return 'SUCCESS'
  if (['USER_INPUT','PLANNER_RESPONSE'].includes(step?.type)) return 'THINKING'
}
function observer(root) {
  const offsets = new Map()
  let fresh = true
  return async function poll() {
    let entries
    try { entries = await fs.readdir(root,{withFileTypes:true}) }
    catch { return {available:false} }
    let latest = -1, status, available = false
    for (const entry of entries) {
      if (!entry.isDirectory()) continue
      const file=path.join(root,entry.name,'.system_generated','logs','transcript.jsonl')
      let fh
      try {
        const stat=await fs.lstat(file)
        if (!stat.isFile() || (await fs.realpath(file))!==file) continue
        available=true
        const old=offsets.get(file)
        if (fresh) {offsets.set(file,{ino:stat.ino,pos:stat.size});continue}
        let pos=old && old.ino===stat.ino && old.pos<=stat.size ? old.pos : 0
        if (stat.size===pos) continue
        const cut=stat.size-pos > 1048576
        if (cut) pos=stat.size-1048576
        fh=await fs.open(file,'r')
        const b=Buffer.alloc(stat.size-pos)
        const {bytesRead}=await fh.read(b,0,b.length,pos)
        const end=b.lastIndexOf(10,bytesRead-1)
        if (end<0) continue
        offsets.set(file,{ino:stat.ino,pos:pos+end+1})
        const lines=b.toString('utf8',0,end).split('\n')
        if (cut) lines.shift()
        for(const line of lines) {
          try {
            const result=classify(JSON.parse(line))
            if (result && stat.mtimeMs>=latest) {latest=stat.mtimeMs;status=result}
          } catch {}
        }
      } catch {} finally {if (fh) await fh.close().catch(()=>{})}
    }
    fresh=false
    return {available,status}
  }
}
module.exports={classify,observer}
