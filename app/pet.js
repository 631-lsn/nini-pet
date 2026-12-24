import {SpriteAtlasRenderer} from './atlas.js'
const canvas=document.querySelector('canvas')
const renderer=new SpriteAtlasRenderer(canvas)
renderer.setScale(1)
renderer.setPet('plush-hug')
await renderer.loadSpritesheet('./pet/spritesheet.webp')
let tick
function draw(){
  renderer.update()
  renderer.ctx.clearRect(0,0,192,208)
  renderer.draw(0,0)
  const def=renderer.getAnimationDef(renderer.currentAnim)
  const period=def.frameDurations?.[renderer.currentFrame]??1000/def.fps
  tick=setTimeout(draw,Math.max(10,period-(performance.now()-renderer.lastFrameTime)+2))
}
window.pet.onChange(name=>{clearTimeout(tick);renderer.setAnimation(name);draw()})
canvas.onpointerdown=e=>{
  if(e.button!==0)return
  canvas.setPointerCapture(e.pointerId)
  window.pet.action('down')
}
canvas.onpointerup=e=>{if(e.button===0)window.pet.action('up')}
canvas.onpointercancel=()=>window.pet.action('cancel')
canvas.oncontextmenu=e=>{e.preventDefault();window.pet.action('menu')}
draw()
window.pet.ready()
