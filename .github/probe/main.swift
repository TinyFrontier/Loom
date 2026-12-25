import Foundation
import CoreText
let font=CTFontCreateWithName("Menlo" as CFString,12,nil)
let blank=Set("\t \u{3000}\u{2003}\u{2009}\u{2000}\u{2001}\u{2002}\u{2004}\u{2005}\u{2006}\u{2008}\u{200a}\u{205f}\u{1680}".utf16)
func apple(_ t:String)->String{let a=NSAttributedString(string:t,attributes:[kCTFontAttributeName as NSAttributedString.Key:font]);let ts=CTTypesetterCreateWithAttributedString(a);func w(_ i:Int)->Double{i==0 ? 0:CTLineGetTypographicBounds(CTTypesetterCreateLine(ts,CFRange(location:0,length:i)),nil,nil,nil)};let u=Array(t.utf16);let ns=t as NSString
 var r:[String]=[];var i=0
 while i<u.count{let c=ns.rangeOfComposedCharacterSequence(at:i);let x=w(i),y=w(i+c.length);defer{i+=c.length}
  if i<4||y-x<1{continue}
  r.append("\(i):\(CTTypesetterSuggestLineBreak(ts,0,Double(x+y)/2))")}
 return r.joined(separator:",")}
let texts=String(decoding:FileHandle.standardInput.readDataToEndOfFile(),as:UTF8.self).components(separatedBy:"\u{1}")
var out=[String](repeating:"",count:texts.count)
let n=4,lock=NSLock()
DispatchQueue.concurrentPerform(iterations:n){k in var r:[(Int,String)]=[];var i=k;while i<texts.count{autoreleasepool{r.append((i,apple(texts[i])))};i+=n};lock.lock();for (i,s) in r{out[i]=s};lock.unlock()}
print(out.joined(separator:"\n"))
