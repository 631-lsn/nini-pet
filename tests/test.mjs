import {observer,classify} from '../app/watch.cjs'
import {SpriteAtlasRenderer} from '../app/atlas.js'
import assert from 'node:assert/strict'
import fs from 'node:fs/promises'
import os from 'node:os'
import path from 'node:path'
const engine=new SpriteAtlasRenderer({getContext(){return {}}})
engine.setPet('plush-hug')
const defs=['IDLE','RUN_RIGHT','RUN_LEFT','WAVING','SUCCESS','ERROR','WAITING','CODING','THINKING'].map(k=>engine.getAnimationDef(k))
assert.deepEqual(defs.map(d=>d.row),[0,1,2,3,4,5,6,7,8])
assert.deepEqual(defs.map(d=>d.frameCount),[6,8,8,4,5,8,6,6,6])
const root=await fs.realpath(await fs.mkdtemp(path.join(os.tmpdir(),'nini-test-')))
try {
 const dir=path.join(root,'demo/.system_generated/logs')
 await fs.mkdir(dir,{recursive:true})
 const file=path.join(dir,'transcript.jsonl')
 const read=observer(root)
 await fs.writeFile(file,'{"status":"ERROR"}\n')
 assert.equal((await read()).status,undefined)
 await fs.appendFile(file,'{"type":"USER_')
 assert.equal((await read()).status,undefined)
 await fs.appendFile(file,'INPUT"}\n')
 assert.equal((await read()).status,'THINKING')
 for (const [step,state] of [[{tool_calls:[{name:'write_to_file'}]},'CODING'],[{tool_calls:[{name:'view_file'}]},'THINKING'],[{tool_calls:[{name:'ask_question'}]},'WAITING'],[{type:'PLANNER_RESPONSE',status:'DONE'},'SUCCESS'],[{status:'ERROR'},'ERROR']]){
   assert.equal(classify(step),state)
   await fs.appendFile(file,JSON.stringify(step)+'\n')
   assert.equal((await read()).status,state)
 }
 console.log('9 animations, 57 frames and synthetic log events passed')
} finally {await fs.rm(root,{recursive:true})}
