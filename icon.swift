import AppKit
let src=NSImage(contentsOfFile:"app/pet/spritesheet.webp")!
let rect=CGRect(x:0,y:0,width:192,height:208)
let cropped=src.cgImage(forProposedRect:nil,context:nil,hints:nil)!.cropping(to:rect)!
let folder=CommandLine.arguments[1]
for n in [16,32,128,256,512] {
 for scale in 1...2 {
  let size=n*scale
  let ctx=CGContext(data:nil,width:size,height:size,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
  ctx.scaleBy(x:CGFloat(size)/1024,y:CGFloat(size)/1024)
  ctx.interpolationQuality = .high
  ctx.addPath(CGPath(roundedRect:CGRect(x:75,y:75,width:874,height:874),cornerWidth:200,cornerHeight:200,transform:nil))
  ctx.clip()
  ctx.setFillColor(CGColor(red:1,green:0.91,blue:0.66,alpha:1))
  ctx.fill(CGRect(x:0,y:0,width:1024,height:1024))
  ctx.draw(cropped,in:CGRect(x:-34,y:-270,width:1092,height:1183))
  let data=NSBitmapImageRep(cgImage:ctx.makeImage()!).representation(using:.png,properties:[:])!
  try data.write(to:URL(fileURLWithPath:folder+"/icon_\(n)x\(n)"+(scale==2 ? "@2x":"")+".png"))
 }
}
