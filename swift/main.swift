import AppKit
let app=NSApplication.shared
let test=CommandLine.arguments.contains("--benchmark")
let prefs=test ? UserDefaults(suiteName:"io.nini.bench.\(getpid())")! : UserDefaults.standard
let win=NSPanel(contentRect:.zero,styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
let counts=[6,8,8,4,5,8,6,6,6]
let labels=["待机","向右跑","向左跑","挥手","跳跃","有点失落","打盹","抱紧玩偶","推眼镜"]
final class Pet:NSImageView {
 let item=NSStatusBar.system.statusItem(withLength:NSStatusItem.variableLength)
 var frames=[[NSImage]]()
 var row = -1, col=0, scaleIndex=1
 var anim:Timer?, monitor:Timer?, watch:Watch?
 var linked=false, sleeping=false, busy=false
 var task=0, gesture=0, direction=0
 var taskUntil=Date(), actionUntil=Date()
 var down=NSPoint.zero, origin=NSPoint.zero
 let queue=DispatchQueue(label:"nini.local",qos:.utility)
 func start(){
  let atlas=NSImage(contentsOf:Bundle.main.url(forResource:"spritesheet",withExtension:"webp")!)!.cgImage(forProposedRect:nil,context:nil,hints:nil)!
  precondition(atlas.width==1536 && atlas.height==1872)
  for (r,n) in counts.enumerated(){
   frames.append((0..<n).map { i in
    let part=atlas.cropping(to:CGRect(x:i*192,y:r*208,width:192,height:208))!
    // A cropped CGImage shares its large atlas backing store. Detach it before display.
    let ctx=CGContext(data:nil,width:192,height:208,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.draw(part,in:CGRect(x:0,y:0,width:192,height:208))
    let frame=NSImage(cgImage:ctx.makeImage()!,size:NSSize(width:192,height:208))
    frame.cacheMode = .never
    return frame
   })
  }
  imageScaling = .scaleProportionallyUpOrDown
  let icon=NSImage(contentsOf:Bundle.main.url(forResource:"tray",withExtension:"png")!)!
  icon.size=NSSize(width:19,height:19);item.button?.image=icon;item.button?.toolTip="小妮妮 · Swift"
  scaleIndex=min(2,max(0,prefs.object(forKey:"size") as? Int ?? 1))
  resize(false)
  win.orderFrontRegardless()
  if test,let path=ProcessInfo.processInfo.environment["NINI_TEST_ROOT"],path.hasPrefix(NSTemporaryDirectory()) {connect(URL(fileURLWithPath:path))}
  else if !test && prefs.bool(forKey:"linked"){connect(nil)}
  buildMenu();play(3,1.4)
  Timer.scheduledTimer(withTimeInterval:2,repeats:true){_ in
   self.sleeping=CGEventSource.secondsSinceLastEventType(.combinedSessionState,eventType:CGEventType(rawValue:UInt32.max)!)>=90 || Date().timeIntervalSince1970.truncatingRemainder(dividingBy:60)<4.8
   self.update()
  }
  NotificationCenter.default.addObserver(self,selector:#selector(recover),name:NSApplication.didChangeScreenParametersNotification,object:nil)
  NSWorkspace.shared.notificationCenter.addObserver(self,selector:#selector(recover),name:NSWorkspace.didWakeNotification,object:nil)
 }
 @objc func recover(){direction=0;win.ignoresMouseEvents=false;resize(false);update()}
 func resize(_ reset:Bool){
  let k:CGFloat=[0.55,0.75,1][scaleIndex]
  let w=(192*k).rounded(),h=(208*k).rounded()
  guard let f=NSScreen.screens.first?.visibleFrame else{return}
  var p=NSPoint(x:f.maxX-w-36,y:f.minY+24)
  if !reset,let saved=prefs.string(forKey:"pos"){p=NSPointFromString(saved)}
  let a=NSScreen.screens.first{$0.frame.contains(p)}?.visibleFrame ?? f
  p.x=max(a.minX,min(a.maxX-w,p.x));p.y=max(a.minY,min(a.maxY-h,p.y))
  win.setFrame(NSRect(x:p.x,y:p.y,width:w,height:h),display:true)
  if !test{prefs.set(NSStringFromPoint(p),forKey:"pos");prefs.set(scaleIndex,forKey:"size")}
 }
 func buildMenu(){
  let m=NSMenu()
  func add(_ title:String,_ tag:Int,_ target:NSMenu,_ on:Bool=false){
   let entry=target.addItem(withTitle:title,action:#selector(handle(_:)),keyEquivalent:"")
   entry.target=self;entry.tag=tag;entry.state=on ? .on : .off
  }
  m.addItem(withTitle:"小妮妮 · "+(watch==nil ? "离线陪伴" : linked ? "已找到任务日志":"等待任务日志"),action:nil,keyEquivalent:"")
  add("联动 Antigravity",10,m,watch != nil)
  m.addItem(.separator())
  let poses=NSMenu(),sizes=NSMenu()
  m.addItem(withTitle:"动作",action:nil,keyEquivalent:"").submenu=poses
  for i in [3,4,7,8,6,5]{add(labels[i],i,poses)}
  m.addItem(withTitle:"大小",action:nil,keyEquivalent:"").submenu=sizes
  for i in 0...2{add(["小","中","大"][i],20+i,sizes,i==scaleIndex)}
  add("回到主屏右下角",30,m);add(win.isVisible ? "暂时隐藏":"显示小妮妮",31,m)
  m.addItem(.separator());add("退出小妮妮",32,m)
  item.menu=m;menu=m
 }
 @objc func handle(_ entry:NSMenuItem){
  switch entry.tag {
  case 10:
   if watch==nil {
    let a=NSAlert();a.messageText="允许小妮妮读取 Antigravity 新增的任务记录？"
    a.informativeText="本机日志可能包含对话和代码。只在本地判断动作，不上传或保存日志。随时可关闭。"
    a.addButton(withTitle:"保持离线");a.addButton(withTitle:"允许联动")
    guard a.runModal() == .alertSecondButtonReturn else{return}
    connect(nil)
   }else{monitor?.invalidate();watch=nil;linked=false;task=0;update()}
   prefs.set(watch != nil,forKey:"linked")
  case 20...22:scaleIndex=entry.tag-20;resize(false)
  case 30:resize(true);win.orderFrontRegardless();recover()
  case 31:if win.isVisible{win.orderOut(nil)}else{win.orderFrontRegardless()};update()
  case 32:app.terminate(nil)
  default:win.orderFrontRegardless();play(entry.tag,2.4)
  }
  buildMenu()
 }
 func connect(_ mock:URL?){
  watch=Watch(mock ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".gemini/antigravity/brain"))
  poll()
  monitor=Timer.scheduledTimer(withTimeInterval:2.5,repeats:true){_ in self.poll()}
 }
 func poll(){
  guard !busy,let w=watch else{return}
  busy=true
  queue.async {
   let (found,r)=w.poll()
   DispatchQueue.main.async{
    self.busy=false
    guard self.watch===w else{return}
    if found != self.linked {self.linked=found;self.buildMenu()}
    if let r=r{
     self.task=r;self.taskUntil=Date().addingTimeInterval([4,5].contains(r) ? 2.6 : 45);self.update()
    }
   }
  }
 }
 func play(_ r:Int,_ seconds:Double){
  gesture=r;actionUntil=Date().addingTimeInterval(seconds);update()
  DispatchQueue.main.asyncAfter(deadline:.now()+seconds){self.update()}
 }
 func update(){
  if Date()>=taskUntil{task=0}
  if Date()>=actionUntil{gesture=0}
  var r=sleeping ? 6:0
  if task != 0{r=task};if gesture != 0{r=gesture};if direction != 0{r=direction}
  if !win.isVisible {anim?.invalidate();row = -1;return}
  if row != r{row=r;col=0;anim?.invalidate();tick()}
 }
 func tick(){
  image=frames[row][col]
  if test {print(row,col,ProcessInfo.processInfo.systemUptime);fflush(stdout)}
  var dt=1.0/[4.5,6,6,4,5.8,3,2,6,4][row]
  if row==0{dt=[2.1,0.09,0.11,0.175,0.2,0.5][col]}
  if row==6{dt=[0.5,0.45,0.5,0.4,1.4,0.45][col]}
  col=(col+1)%counts[row]
  anim=Timer(timeInterval:dt,repeats:false){_ in self.tick()}
  RunLoop.main.add(anim!,forMode:.common)
 }
 override func acceptsFirstMouse(for event:NSEvent?)->Bool{true}
 override func mouseDown(with event:NSEvent){origin=win.frame.origin;down=NSEvent.mouseLocation}
 override func mouseDragged(with event:NSEvent){
  let p=NSEvent.mouseLocation,dx=p.x-down.x,dy=p.y-down.y
  if direction==0 && hypot(dx,dy)<3{return}
  let x=origin.x+dx
  if x != win.frame.minX || direction==0 {direction=x<win.frame.minX ? 2:1}
  win.setFrameOrigin(NSPoint(x:x,y:origin.y+dy));update()
 }
 override func mouseUp(with event:NSEvent){
  if direction==0 {play(Bool.random() ? 3:4,1.4)}
  else {direction=0;prefs.set(NSStringFromPoint(win.frame.origin),forKey:"pos");resize(false);update()}
 }
}
if !test && NSRunningApplication.runningApplications(withBundleIdentifier:Bundle.main.bundleIdentifier!).count>1{exit(0)}
app.setActivationPolicy(.accessory)
win.isOpaque=false;win.backgroundColor = .clear;win.level = .floating;win.hasShadow=false;win.hidesOnDeactivate=false
win.collectionBehavior=[.canJoinAllSpaces,.fullScreenAuxiliary]
let pet=Pet(frame:NSRect(x:0,y:0,width:144,height:156))
win.contentView=pet
pet.start()
app.run()
