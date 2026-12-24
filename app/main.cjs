const {app,BrowserWindow,ipcMain,Menu,Tray,screen,nativeImage,dialog,powerMonitor}=require('electron')
const path=require('node:path'),fs=require('node:fs')
const {observer}=require('./watch.cjs')
const dir=path.join(app.getPath('appData'),'NiniPet')
fs.mkdirSync(dir,{recursive:true})
app.setPath('userData',dir)
const conf=path.join(dir,'settings.json')
const prefs={scale:.75,link:false}
try{Object.assign(prefs,JSON.parse(fs.readFileSync(conf,'utf8')))}catch{}
if(![.55,.75,1].includes(prefs.scale))prefs.scale=.75
const save=()=>fs.writeFileSync(conf,JSON.stringify(prefs))
let win,tray,drag,ticker,expiry,timeout,probe,linked=false,hidden=false
let pose='IDLE',task=null,playing=false,rest=false
if (!app.requestSingleInstanceLock()) app.quit()
else {
  app.on('second-instance',()=>{if(win)show()})
  app.whenReady().then(start)
}
function update(){
  const next=drag?.direction || (playing || task || (rest?'WAITING':'IDLE'))
  if(next!==pose){pose=next;win.webContents.send('pose',pose)}
}
function play(name,ms=1400){
  clearTimeout(timeout);playing=name;update()
  timeout=setTimeout(()=>{playing=false;update()},ms)
}
function setTask(state){
  clearTimeout(expiry);task=state;update()
  if(task)expiry=setTimeout(()=>setTask(null),['SUCCESS','ERROR'].includes(task)?2600:45000)
}
function link(){
  clearInterval(ticker);probe=null;linked=false;setTask(null)
  if(prefs.link!==true)return
  const current=probe=observer(path.join(app.getPath('home'),'.gemini','antigravity','brain'))
  let busy=false
  const refresh=async()=>{
    if(busy)return
    busy=true
    try{
      const {available,status}=await current()
      if(probe!==current)return
      if(available!==linked){linked=available;menu()}
      if(status)setTask(status)
    } finally {busy=false}
  }
  refresh();ticker=setInterval(refresh,2500)
}
function resize(reset=false){
  let width=Math.round(192*prefs.scale),height=Math.round(208*prefs.scale)
  let area=screen.getPrimaryDisplay().workArea
  let x=area.x+area.width-width-36,y=area.y+area.height-height-24
  if(!reset&&Number.isFinite(prefs.x)&&Number.isFinite(prefs.y)){
    const a=screen.getDisplayNearestPoint({x:prefs.x,y:prefs.y}).workArea
    x=Math.max(a.x,Math.min(a.x+a.width-width,prefs.x))
    y=Math.max(a.y,Math.min(a.y+a.height-height,prefs.y))
  }
  win.setBounds({x,y,width,height})
  prefs.x=x;prefs.y=y;save()
}
function show(){hidden=false;win.showInactive();menu()}
function menu(){
  const actions=[['挥挥手','WAVING'],['跳起来','JUMPING'],['抱紧玩偶','CODING'],['推眼镜','THINKING'],['打个盹','WAITING'],['有点失落','ERROR']]
  const m=Menu.buildFromTemplate([
    {label:'小妮妮   ·   '+(prefs.link?(linked?'已找到任务日志':'等待任务日志'):'离线陪伴'),enabled:false},
    {label:'联动 Antigravity',type:'checkbox',checked:!!prefs.link,click:()=>{
      if(!prefs.link&&dialog.showMessageBoxSync({type:'question',message:'允许小妮妮读取新增的 Antigravity 任务记录？',detail:'本机读取最近的会话日志以切换动作，记录可能包含对话和代码。不会上传或另存记录。可随时在此关闭。',buttons:['保持离线','允许联动'],defaultId:0,cancelId:0})!==1){menu();return}
      prefs.link=!prefs.link;save();link();menu()
    }},
    {type:'separator'},
    {label:'动作',submenu:actions.map(([label,state])=>({label,click(){show();play(state,2400)}}))},
    {label:'大小',submenu:[.55,.75,1].map((scale,i)=>({label:['小','中','大'][i],type:'radio',checked:prefs.scale===scale,click(){prefs.scale=scale;resize();menu()}}))},
    {label:'回到主屏右下角',click(){drag=null;win.setIgnoreMouseEvents(false);resize(true);show()}},
    {label:hidden?'显示小妮妮':'暂时隐藏',click(){if(hidden)show();else{hidden=true;win.hide();menu()}}},
    {type:'separator'},{label:'退出小妮妮',click:()=>app.quit()}])
  tray.setContextMenu(m)
  return m
}
function start(){
  app.dock?.hide()
  const icon=nativeImage.createFromPath(path.join(__dirname,'tray.png'))
  const tiny=icon.isEmpty()?nativeImage.createEmpty():icon.resize({height:18})
  tray=new Tray(tiny);if(tiny.isEmpty())tray.setTitle('🧸')
  tray.setToolTip('小妮妮')
  win=new BrowserWindow({show:false,frame:false,transparent:true,alwaysOnTop:true,acceptFirstMouse:true,hasShadow:false,resizable:false,fullscreenable:false,skipTaskbar:true,webPreferences:{sandbox:true,contextIsolation:true,nodeIntegration:false,preload:path.join(__dirname,'bridge.cjs')}})
  win.setVisibleOnAllWorkspaces(true,{visibleOnFullScreen:true})
  win.webContents.setWindowOpenHandler(()=>({action:'deny'}))
  win.webContents.on('will-navigate',e=>e.preventDefault())
  win.webContents.on('render-process-gone',()=>app.quit())
  win.on('closed',()=>app.quit())
  resize();menu()
  screen.on('display-removed',()=>resize())
  powerMonitor.on('resume',()=>{drag=null;win.setIgnoreMouseEvents(false);resize()})
  ipcMain.on('action',(e,a)=>{
    if(e.sender!==win.webContents)return
    if(a==='menu'){menu().popup({window:win});return}
    if(a==='down'){
      drag={origin:screen.getCursorScreenPoint(),start:win.getBounds(),last:Date.now()}
      move(drag)
    }else if(drag){
      const tapped=!drag.direction&&a==='up'
      drag=null;resize()
      if(tapped)play(Math.random()<.6?'WAVING':'JUMPING')
      update()
    }
  })
  ipcMain.once('ready',()=>{
    show();link();play('WAVING')
    if(process.argv.includes('--nini-test')){
      setTimeout(async()=>{
        const image=await win.webContents.capturePage()
        console.log('NINI_RENDER',image.getSize(),image.toPNG().length)
        app.exit(image.toPNG().length>2500?0:1)
      },1100)
    }
    setInterval(()=>{
      if(hidden||drag)return
      rest=powerMonitor.getSystemIdleTime()>=90||Date.now()%60000<4800
      update()
    },2000)
  })
  win.loadFile(path.join(__dirname,'index.html'))
}
function move(d){
  if(drag!==d)return
  const p=screen.getCursorScreenPoint(),dx=p.x-d.origin.x,dy=p.y-d.origin.y
  if(Date.now()-d.last>12000){drag=null;resize();update();return}
  if(d.direction||Math.hypot(dx,dy)>3){
    const x=d.start.x+dx,y=d.start.y+dy
    if(x!==prefs.x||y!==prefs.y){
      d.direction=x<prefs.x?'RUN_LEFT':x>prefs.x?'RUN_RIGHT':d.direction||'RUN_RIGHT'
      d.last=Date.now();prefs.x=x;prefs.y=y;win.setPosition(x,y);update()
    }
  }
  setTimeout(()=>move(d),16)
}
