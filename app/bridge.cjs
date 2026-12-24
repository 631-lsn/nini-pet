const {ipcRenderer:ipc,contextBridge}=require('electron')
contextBridge.exposeInMainWorld('pet',{
  onChange:fn=>ipc.on('pose',(_,name)=>fn(name)),
  ready:()=>ipc.send('ready'),
  action:a=>ipc.send('action',a)
})
