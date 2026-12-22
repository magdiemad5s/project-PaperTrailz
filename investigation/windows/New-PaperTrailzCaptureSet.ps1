# Standalone offline script for Windows PowerShell 5.1 or PowerShell 7.
# Review the 12 original-to-crop mappings in the local Review-crops.html when finished.
[CmdletBinding()]
param(
 [string]$Source=[IO.Path]::Combine([Environment]::GetFolderPath('UserProfile'),'Pictures','Screenshots'),
 [string]$Validation='F:\PaperTrailz Validation',
 [string]$SplunkVersionFile='F:\Program Files\Splunk\etc\splunk.version'
)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$inv=[Globalization.CultureInfo]::InvariantCulture
$offset=[TimeSpan]::FromHours(3) # confirmed by the owner for this capture session
function Get-PtzDigest([byte[]]$bytes) {
 $alg=[Security.Cryptography.SHA256]::Create()
 try { return [BitConverter]::ToString($alg.ComputeHash($bytes)).Replace('-','').ToLowerInvariant() }
 finally { $alg.Dispose() }
}
function Read-PtzZipEntry($entry) {
 $s=$entry.Open()
 $m=[IO.MemoryStream]::new()
 try { $s.CopyTo($m); return ,$m.ToArray() } finally { $s.Dispose(); $m.Dispose() }
}
function Write-PtzText([string]$path,[string]$body) {
 $stream=[IO.File]::Open($path,[IO.FileMode]::CreateNew)
 try {$buf=[Text.UTF8Encoding]::new($true).GetPreamble()+[Text.Encoding]::UTF8.GetBytes($body);$stream.Write($buf,0,$buf.Length)}
 finally {$stream.Dispose()}
}
function New-PtzArchive([string]$folder,[string]$zip,[string]$index,[string]$key,[string]$hashKey) {
 $outZip=[IO.Compression.ZipFile]::Open($zip,[IO.Compression.ZipArchiveMode]::Create)
 try {
  foreach($f in (Get-ChildItem -LiteralPath $folder -File | Sort-Object Name)){
   [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($outZip,$f.FullName,$f.Name,[IO.Compression.CompressionLevel]::Optimal)
  }
 } finally {$outZip.Dispose()}
 $reader=[IO.Compression.ZipFile]::OpenRead($zip)
 try {
  if($reader.Entries.Count -ne 13){throw 'Unexpected ZIP member count.'}
  $csvBytes=Read-PtzZipEntry $reader.GetEntry($index)
  if((Get-PtzDigest $csvBytes) -ne (Get-FileHash -LiteralPath (Join-Path $folder $index) -Algorithm SHA256).Hash){throw 'CSV inside archive differs.'}
  $records=@([Text.Encoding]::UTF8.GetString($csvBytes).TrimStart([char]0xfeff) | ConvertFrom-Csv)
  if($records.Count -ne 12){throw 'The archive CSV must have exactly 12 data rows.'}
  $seen=@{}
  foreach($row in $records){
   $file=$row.$key
   if($seen.ContainsKey($file)){throw "Duplicate archive name $file"}
   $seen[$file]=$true
   $buf=Read-PtzZipEntry $reader.GetEntry($file)
   if((Get-PtzDigest $buf) -ne $row.$hashKey){throw "Digest mismatch in $file"}
   if($index -eq 'captions.csv'){
     $sourceFile=Join-Path $Source $row.autosave
     if((Get-FileHash -Algorithm SHA256 -LiteralPath $sourceFile).Hash -ne $row.sha256){throw "Original changed: $sourceFile"}
     if((Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $folder $file)).Hash -ne $row.sha256){throw "Evidence copy changed: $file"}
   }
  }
 } finally {$reader.Dispose()}
}
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
if(-not ('PTZCapture' -as [type])){
Add-Type -TypeDefinition @'
// Purely local PNG region copy. Supports non-interlaced 8- and 16-bit RGB / RGBA.
// Original file data is never written by this class.
using System;
using System.IO;
using System.IO.Compression;
using System.Text;
using System.Collections.Generic;
public sealed class PTZCapture {
 public int Width,Height;
 int bpp,step;
 byte[] data,header;
 List<byte[]> profiles = new List<byte[]>();
 static readonly byte[] Sig={137,80,78,71,13,10,26,10};
 static uint U(byte[] p,int i){return ((uint)p[i]<<24)|((uint)p[i+1]<<16)|((uint)p[i+2]<<8)|p[i+3];}
 static void Put(byte[] b,int i,uint x){for(int j=3;j>=0;--j){b[i+j]=(byte)x;x>>=8;}}
 static void Out(Stream s,uint x){byte[] a=new byte[4];Put(a,0,x);s.Write(a,0,4);}
 static readonly uint[] Table=MakeTable();
 static uint[] MakeTable(){uint[] t=new uint[256]; for(uint i=0;i<256;i++){uint c=i;for(int j=0;j<8;j++)c=(c>>1)^((c&1)!=0?0xedb88320u:0u);t[i]=c;}return t;}
 static uint CRC(byte[] v,int pos,int len){uint u=0xffffffff;int last=pos+len;for(int i=pos;i<last;i++)u=Table[(u^v[i])&255]^(u>>8);return ~u;}
 static uint Adler(byte[] v){uint x=1,y=0;foreach(byte b in v){x=(x+b)%65521;y=(y+x)%65521;}return y*65536+x;}
 static void Check(bool yes,string s){if(!yes)throw new InvalidDataException(s);}
 static void Chunk(Stream stream,string tag,byte[] parts) {
  byte[] p=new byte[4+parts.Length]; Encoding.ASCII.GetBytes(tag).CopyTo(p,0);parts.CopyTo(p,4);
  Out(stream,(uint)parts.Length);stream.Write(p,0,p.Length);Out(stream,CRC(p,0,p.Length));
 }
 static int Predictor(int a,int b,int c){
  int pa=Math.Abs(b-c),pb=Math.Abs(a-c),pc=Math.Abs(a+b-2*c);
  return pa<=pb&&pa<=pc?a:pb<=pc?b:c;
 }
 public PTZCapture(byte[] bytes){
  for(int i=0;i<8;i++)Check(bytes[i]==Sig[i],"Bad PNG signature");
  int pos=8;bool ended=false;
  MemoryStream idat=new MemoryStream();
  while(pos<bytes.Length){
   Check(bytes.Length-pos>=12,"PNG truncated");
   int n=checked((int)U(bytes,pos));
   Check(n<=bytes.Length-pos-12,"Chunk size invalid");
   string key=Encoding.ASCII.GetString(bytes,pos+4,4);
   Check(U(bytes,pos+8+n)==CRC(bytes,pos+4,4+n),"Bad PNG CRC "+key);
   if(key=="IHDR"){Check(n==13&&pos==8,"Invalid IHDR");header=new byte[13];Buffer.BlockCopy(bytes,pos+8,header,0,13);}
   else if(key=="IDAT"){idat.Write(bytes,pos+8,n);}
   else if(key=="IEND"){ended=true;Check(pos+12==bytes.Length&&n==0,"Unexpected PNG tail");break;}
   else if(key=="acTL")throw new InvalidDataException("Animated PNG omitted");
   else if(key=="sRGB"||key=="gAMA"||key=="iCCP"||key=="cHRM"||key=="tRNS"||key=="sBIT"||key=="cICP"){
    byte[] copy=new byte[n+12];Buffer.BlockCopy(bytes,pos,copy,0,n+12);profiles.Add(copy);
   }
   pos+=n+12;
  }
  Check(ended&&header!=null,"Incomplete PNG");
  Width=checked((int)U(header,0));Height=checked((int)U(header,4));
  Check(Width>0&&Height>0&&Width<16385&&Height<16385&&(long)Width*Height<=40000000,"Unexpected dimensions");
  Check((header[8]==8||header[8]==16)&&(header[9]==2||header[9]==6)&&header[10]==0&&header[11]==0&&header[12]==0,"Expected a non-interlaced RGB or RGBA Snipping Tool PNG");
  step=header[8]/8;bpp=(header[9]==2?3:4)*step;
  byte[] z=idat.ToArray();Check(z.Length>6&&(z[0]&15)==8&&((z[0]*256+z[1])%31)==0,"Bad zlib header");
  int stride=Width*bpp;
  byte[] buf=new byte[(stride+1)*Height];
  using(DeflateStream stream=new DeflateStream(new MemoryStream(z,2,z.Length-6),CompressionMode.Decompress)){
    int k=0;while(k<buf.Length){int n=stream.Read(buf,k,buf.Length-k);Check(n>0,"Incomplete rows");k+=n;}
    Check(stream.ReadByte()==-1,"Surplus rows");
  }
  Check(Adler(buf)==U(z,z.Length-4),"Pixel checksum failed");
  data=new byte[stride*Height];
  for(int y=0;y<Height;y++){
    int src=y*(stride+1),filter=buf[src++];Check(filter<=4,"Bad row filter");
    for(int x=0;x<stride;x++){
      int k=y*stride+x,a=x>=bpp?data[k-bpp]:0,b=y>0?data[k-stride]:0,c=x>=bpp&&y>0?data[k-stride-bpp]:0;
      int pred=filter==0?0:filter==1?a:filter==2?b:filter==3?(a+b)/2:Predictor(a,b,c);
      data[k]=unchecked((byte)(buf[src+x]+pred));
    }
  }
 }
 // Screen anchors from the supplied previews. They reject misplaced or unrelated captures.
 public bool Anchor(int x,int y,int referenceHeight,string tone) {
   int xx=(int)Math.Round(x*Width/2048.0),yy=(int)Math.Round(y*Height/(double)referenceHeight);
   int k=(yy*Width+xx)*bpp;int r=data[k],g=data[k+step],b=data[k+2*step];
   if(tone=="green")return g>r+12&&g>b&&g<145;
   if(tone=="blue")return b>r+65&&b>g+15;
   if(tone=="orange")return r>g+45&&r>b+55;
   if(tone=="dark")return r<90&&g<90&&b<90;
   if(tone=="white")return r>=225&&g>=225&&b>=225;
   if(tone=="recipe")return g>r+5&&g>b+4&&g>185;
   return false;
 }
 public void SaveRegion(string path,int left,int top,int right,int bottom){
  int w=right-left,h=bottom-top;
  Check(w>0&&h>0&&left>=0&&top>=0&&right<=Width&&bottom<=Height,"Crop outside original");
  int row=w*bpp;
  byte[] buf=new byte[h*(1+row)];
  for(int y=0;y<h;y++)Buffer.BlockCopy(data,((y+top)*Width+left)*bpp,buf,y*(row+1)+1,row);
  MemoryStream z=new MemoryStream();z.WriteByte(0x78);z.WriteByte(0x9c);
  using(DeflateStream ds=new DeflateStream(z,CompressionMode.Compress,true)){ds.Write(buf,0,buf.Length);}
  Out(z,Adler(buf));byte[] ih=(byte[])header.Clone();Put(ih,0,(uint)w);Put(ih,4,(uint)h);
  using(FileStream f=new FileStream(path,FileMode.CreateNew,FileAccess.Write)){
   f.Write(Sig,0,8);Chunk(f,"IHDR",ih);foreach(byte[] v in profiles) f.Write(v,0,v.Length); Chunk(f,"IDAT",z.ToArray());Chunk(f,"IEND",new byte[0]);
  }
  PTZCapture roi=new PTZCapture(File.ReadAllBytes(path));
  Check(roi.Width==w&&roi.Height==h&&bpp==roi.bpp,"Invalid derivative dimensions");
  for(int y=0;y<h;y++)for(int i=0;i<row;i++)Check(roi.data[y*row+i]==data[((y+top)*Width+left)*bpp+i],"Pixel mismatch");
 }
}
'@
}
$instructions=@'
label	tool	tool_version	version_source	exhibit_or_lookup	action	observation	reference_width	reference_height	crop_left	crop_top	crop_right	crop_bottom
01-Splunk-dashboard-top	Splunk Enterprise	Unverified	No version visible. Prior Windows validation reported 10.9.0.3 separately.	ptz_events.csv / 7K2	Inspect the top of the dashboard with All requests selected.	The PaperTrailz simulation shows 49 redirects, 42 to /meals and 00:17:00 between edits. The timeline and destination chart cover the whole case.	2048	1037	124	71	2033	748
01-Splunk-dashboard-bottom	Splunk Enterprise	Unverified	No version visible. Prior Windows validation reported 10.9.0.3 separately.	ptz_events.csv / 7K2	Inspect the lower dashboard and visible request details.	The two simulated configuration changes are visible above the server and client table. Four /books rows precede the first visible /meals row. This view shows only part of the table.	2048	1038	124	548	2034	1026
02-Splunk-history	Splunk Enterprise	Unverified	No version visible. Prior Windows validation reported 10.9.0.3 separately.	E04 via ptz_events.csv	Filter change events for 7K2 and sort by numeric epoch.	The campaign-admin label appears on both simulated edits on 2026-12-12 in Amman. At 15:13:39.412671 /books changed to /meals. At 15:30:39.412858 /meals changed back to /books.	2048	501	109	115	2048	419
03-Splunk-destinations	Splunk Enterprise	Unverified	No version visible. Prior Windows validation reported 10.9.0.3 separately.	E03 via ptz_events.csv	Count distinct request IDs by destination for HTTP 302 redirects.	The results show 7 requests to /books and 42 to /meals. The counts represent simulated requests.	2048	501	109	115	2048	419
04-Splunk-receipts	Splunk Enterprise	Unverified	No version visible. Prior Windows validation reported 10.9.0.3 separately.	E03 and E06 via ptz_events.csv	Compare the two simulated client labels by request ID, status and received path.	The simulated student received /meals at 15:18:59.436225 and the organizer received /books at 15:30:59.423734 on 2026-12-12 in Amman. Both rows show HTTP 302 and matching paths.	2048	528	109	115	2048	440
05-Splunk-consistency	Splunk Enterprise	Unverified	No version visible. Prior Windows validation reported 10.9.0.3 separately.	E03 and E06 via ptz_events.csv	Count redirects, distinct request IDs and missing or unequal receipt destinations.	The lookup returns 49 simulated redirects, 49 distinct request IDs and 0 mismatches.	2048	491	109	115	2048	405
06-Autopsy-image	Autopsy	4.23.1	Visible window title	E01-CampusHope.dd	Inspect the data source and disk root.	The selected image contains Artwork and Records. CAMPUSHOPE appears as the volume label entry. The listing timestamps belong to the file system.	2048	1150	2	96	1513	385
07-Autopsy-artwork	Autopsy	4.23.1	Visible window title	E01 / Artwork	Inspect the two image files and preview the selected artwork.	Approved.png is selected and listed as 190699 bytes. Draft.png is listed as 190664 bytes. The preview shows the Books for every desk poster and its QR code.	2048	1150	551	96	1400	1116
08-Autopsy-approval	Autopsy	4.23.1	Visible window title	E01 / Records / Approval.txt	Read the selected approval and reference digest.	The fictional print approval names Approved.png and instructs that drafts be discarded. Its reference SHA-256 is 9ab886cd3ba91728cc9d88783ccc10e218ad6cf976318460d9903c5ae450b77d.	2048	1150	551	96	1731	782
09-CyberChef-SHA256	CyberChef hosted at gchq.github.io	Unverified	Hosted build approved by user. No numbered version shown	E01 / Approved.png	Apply SHA2 with Size 256 and Rounds 64 to the exported PNG.	The 190699-byte artwork produced 9ab886cd3ba91728cc9d88783ccc10e218ad6cf976318460d9903c5ae450b77d, matching Approval.txt. This is the artwork digest, separate from the screenshot hash.	2048	1150	409	152	2048	743
10-CyberChef-approved	CyberChef hosted at gchq.github.io	Unverified	Hosted build approved by user. No numbered version shown	E01 / Approved.png	Parse the approved QR code with Normalise image unchecked.	Approved.png, 190699 bytes, decoded to http://127.0.0.1:8765/r/7K2.	2048	1146	408	150	2048	743
11-CyberChef-render	CyberChef hosted at gchq.github.io	Unverified	Hosted build approved by user. No numbered version shown	E02-print-render.jpg	Parse the rendered poster with Normalise image unchecked and compare the two output tabs.	The selected JPEG is 122915 bytes. Both output tabs display http://127.0.0.1:8765/r/7K2.	2048	1141	408	147	2048	792
'@
$views=@($instructions | ConvertFrom-Csv -Delimiter ([char]9))
if($views.Count -ne 12){throw 'The view plan must contain exactly twelve captures.'}
$Source=(Resolve-Path -LiteralPath $Source).ProviderPath
$Validation=(Resolve-Path -LiteralPath $Validation).ProviderPath
$legacy=Join-Path (Join-Path $Validation 'Screenshots') '2026-12-22'
$matchPattern='(?<![0-9])2026[-_ .]?12[-_ .]?22[ T_.-]+(19)[-_. ]?(4[2-9]|50)[-_. ]?([0-5][0-9])(?: *\([0-9]+\))?$'
$all=@(foreach($f in (Get-ChildItem -File -LiteralPath $Source -Filter '*.png')){
 if($f.BaseName -match $matchPattern){
  $stamp='20261222'+$Matches[1]+$Matches[2]+$Matches[3]
  $dto=[DateTimeOffset]::new([datetime]::ParseExact($stamp,'yyyyMMddHHmmss',$inv),$offset)
  $s=(Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
  [pscustomobject]@{ File=$f; Time=$dto; Digest=$s }
 }
})
$files=@($all | Sort-Object Time, @{Expression={$_.File.Name}} | Group-Object Digest | ForEach-Object {$_.Group[0]} | Sort-Object Time)
if($files.Count -ne 12 -or @($files.Time | Sort-Object -Unique).Count -ne 12){
 throw "Found $($files.Count) unique PNGs. Need exactly 12 distinct autosaves with unique date/time names between 19:42:00 and 19:50:59. No archive created. Check the inputs without renaming any original."
}
$prev=@{}
if(Test-Path -LiteralPath $legacy -PathType Container){
 foreach($f in (Get-ChildItem -LiteralPath $legacy -File -Filter '*.png')){
  $sha=(Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash
  if(!$prev.ContainsKey($sha)){$prev[$sha]=@()}
  $prev[$sha]+=$f.Name
  if($f.Name -eq '01-Splunk-dashboard-top.png' -and $sha -ne $files[0].Digest){throw 'Existing dashboard-top is not byte-identical to the first autosave. Check the source set.'}
 }
}
$localVersion='Not checked'
if($SplunkVersionFile -and (Test-Path -LiteralPath $SplunkVersionFile -PathType Leaf)){
 $line=Get-Content -LiteralPath $SplunkVersionFile | Where-Object {$_ -match '^VERSION\s*=\s*[0-9]+(\.[0-9]+)+\s*$'} | Select-Object -First 1
 if($line){$localVersion=($line -split '=')[1].Trim()}
}
$primary='PaperTrailz-Windows-Screenshots.zip'
$secondary='PaperTrailz-Windows-Crops.zip'
$unique=[guid]::NewGuid().ToString('N').Substring(0,10)
$stage=Join-Path $Validation ('PTZ-2026-12-22-'+$unique)
if(Test-Path -LiteralPath $stage){throw 'Unique output collision.'}
[void](New-Item -ItemType Directory -Path $stage)
$originalDir=Join-Path $stage 'Originals'
$cropDir=Join-Path $stage 'Crops'
[void](New-Item -ItemType Directory -Path $originalDir)
[void](New-Item -ItemType Directory -Path $cropDir)
$captions=@()
$crops=@()
for($i=0;$i -lt 12;$i++){
 $sourceItem=$files[$i]; $file=$sourceItem.File; $v=$views[$i]
 if($file.Name -match '^[=+@-]'){throw 'Unexpected autosave filename. Check manually.'}
 $name=$v.label+'.png'
 $cropName=$v.label+'-crop.png'
 $src=$file.FullName
 $sourceBytes=[IO.File]::ReadAllBytes($src)
 if((Get-PtzDigest $sourceBytes) -ne $sourceItem.Digest){throw "File changed during processing: $src"}
 $image=[PTZCapture]::new($sourceBytes)
 $refH=[int]$v.reference_height
 $w=$image.Width; $h=$image.Height
 if([Math]::Abs($h*2048.0/$w-$refH) -gt 6){throw "Unexpected aspect ratio: $src for $name. Check the order."}
 # The two 501-high previews have the same dimensions. Only the destination
 # search has the blue focus border along the top of the query box.
 $focusBorder=$false
 if($i -eq 2 -or $i -eq 3){
  foreach($ySample in 120..132){
   if($image.Anchor(350,$ySample,$refH,'blue')){$focusBorder=$true; break}
  }
 }
 $correct=switch($i) {
  0 {$image.Anchor(1465,609,$refH,'orange') -and $image.Anchor(1465,398,$refH,'white')}
  1 {$image.Anchor(1465,398,$refH,'orange') -and $image.Anchor(1465,636,$refH,'white')}
  2 {!$focusBorder -and $image.Anchor(450,49,$refH,'white') -and $image.Anchor(520,280,$refH,'white')}
  3 {$focusBorder -and $image.Anchor(450,49,$refH,'white') -and $image.Anchor(520,280,$refH,'white')}
  4 {$image.Anchor(450,49,$refH,'white')}
  5 {$image.Anchor(450,49,$refH,'white')}
  6 {$image.Anchor(680,710,$refH,'white') -and $image.Anchor(714,255,$refH,'white')}
  7 {$image.Anchor(575,752,$refH,'green') -and $image.Anchor(714,255,$refH,'blue')}
  8 {$image.Anchor(694,805,$refH,'white') -and $image.Anchor(714,255,$refH,'blue')}
  9 {$image.Anchor(390,32,$refH,'dark') -and $image.Anchor(855,270,$refH,'white') -and $image.Anchor(1901,270,$refH,'green')}
  10 {$image.Anchor(390,32,$refH,'dark') -and $image.Anchor(855,270,$refH,'recipe') -and $image.Anchor(1901,270,$refH,'green')}
  11 {$image.Anchor(390,32,$refH,'dark') -and $image.Anchor(855,270,$refH,'recipe') -and $image.Anchor(1886,264,$refH,'white')}
 }
 if(!$correct){ throw "Layout does not match the inspected preview for $name ($src). Check the mapping. Nothing was overwritten." }
 $x=[int][Math]::Floor([double]$v.crop_left*$w/2048)
 $y=[int][Math]::Floor([double]$v.crop_top*$h/$refH)
 $r=[int][Math]::Ceiling([double]$v.crop_right*$w/2048)
 $b=[int][Math]::Ceiling([double]$v.crop_bottom*$h/$refH)
 $rawPath=Join-Path $originalDir $name
 $cropPath=Join-Path $cropDir $cropName
 [IO.File]::Copy($src,$rawPath,$false)
 if((Get-FileHash -LiteralPath $rawPath -Algorithm SHA256).Hash -ne $sourceItem.Digest){throw "Copy verification failed for $name"}
 $image.SaveRegion($cropPath,$x,$y,$r,$b)
 $matchesOnF=($prev[$sourceItem.Digest] -join ' | ')
 if($matchesOnF -match '^[=+@-]'){$matchesOnF="'"+$matchesOnF}
 $captions+=[pscustomobject][ordered]@{
  filename=$name;autosave=$file.Name;capture_time=$sourceItem.Time.ToString("yyyy-MM-dd'T'HH:mm:sszzz",$inv)
  utc_offset='+03:00';capture_utc=$sourceItem.Time.UtcDateTime.ToString('yyyy-MM-ddTHH:mm:ssZ',$inv)
  capture_source='Snipping Tool autosave filename to seconds. Session offset confirmed by owner.'
  creation_utc=$file.CreationTimeUtc.ToString('o',$inv);last_write_utc=$file.LastWriteTimeUtc.ToString('o',$inv)
  tool=$v.tool;tool_version=$v.tool_version;version_source=$v.version_source
  splunk_current_version_file=$(if($i -lt 6){$localVersion}else{''})
  exhibit_or_lookup=$v.exhibit_or_lookup;action=$v.action;observation=$v.observation
  width=$w;height=$h;size_bytes=$sourceBytes.Length;sha256=$sourceItem.Digest
  matching_existing_copies=$matchesOnF
 }
 $crops+=[pscustomobject][ordered]@{
  filename=$cropName;original=$name;original_sha256=$sourceItem.Digest
  capture_time=$captions[$i].capture_time;utc_offset=$captions[$i].utc_offset;capture_utc=$captions[$i].capture_utc
  capture_source=$captions[$i].capture_source;tool=$v.tool;tool_version=$v.tool_version;version_source=$v.version_source
  exhibit_or_lookup=$v.exhibit_or_lookup;action=$v.action;observation=$v.observation
  left=$x;top=$y;right_exclusive=$r;bottom_exclusive=$b
  width=($r-$x);height=($b-$y);sha256=(Get-FileHash -LiteralPath $cropPath -Algorithm SHA256).Hash.ToLowerInvariant()
  verification='Decoded pixels match the specified original rectangle. No resizing or retouching.'
 }
 Write-Host ('Verified {0}  {1}  {2}' -f $name,$file.Name,$sourceItem.Digest)
}
$captionPath=Join-Path $originalDir 'captions.csv'
$cropCsv=Join-Path $cropDir 'crops.csv'
$captions | Export-Csv -NoTypeInformation -NoClobber -Encoding UTF8 -LiteralPath $captionPath
$crops | Export-Csv -NoTypeInformation -NoClobber -Encoding UTF8 -LiteralPath $cropCsv
$rawTemp=Join-Path $stage 'checking-originals.zip'
$cropTemp=Join-Path $stage 'checking-crops.zip'
New-PtzArchive $originalDir $rawTemp 'captions.csv' 'filename' 'sha256'
New-PtzArchive $cropDir $cropTemp 'crops.csv' 'filename' 'sha256'
$parent=$Validation
if((Test-Path -LiteralPath (Join-Path $Validation $primary)) -or (Test-Path -LiteralPath (Join-Path $Validation $secondary))){$parent=$stage}
$rawZip=Join-Path $parent $primary
$cropZip=Join-Path $parent $secondary
[IO.File]::Move($rawTemp,$rawZip)
[IO.File]::Move($cropTemp,$cropZip)
$reviewPath=Join-Path $stage 'Review-crops.html'
$preview=@(
 '<!doctype html><html lang="en"><head><meta charset="utf-8">'
 '<meta http-equiv="Content-Security-Policy" content="default-src &#39;none&#39;; img-src &#39;self&#39; file:; style-src &#39;unsafe-inline&#39;">'
 '<title>PaperTrailz | Review crops</title>'
 '<style>body{margin:3em auto;padding:0 5%;max-width:1320px;background:#f6f8fc;color:#0a1734;font:16px/1.5 Segoe UI,Arial,sans-serif}section{break-inside:avoid;padding:1.5em 0;border-top:1px solid #bdc9dd}img{display:block;max-width:100%;height:auto;margin:16px auto}h2{color:#1147bc;font-size:1.2rem}small{overflow-wrap:anywhere}a{color:#1643ae}</style></head><body>'
 '<h1>PaperTrailz &nbsp; / &nbsp; Windows captures</h1>'
 '<p>All requests were simulated. The image previews below show the cropped copies. Each link opens the unmodified original locally. Original browser captures include personal tabs and bookmarks.</p>'
 foreach($row in $captions){
   $base=[IO.Path]::GetFileNameWithoutExtension($row.filename)
   $description=[System.Net.WebUtility]::HtmlEncode($row.observation)
   '<section><h2>'+ $base +'</h2><a href="Originals/'+$row.filename+'">Original PNG</a> &middot; '+$row.capture_time+'<p>'+$description+'</p><a href="Crops/'+$base+'-crop.png"><img src="Crops/'+$base+'-crop.png" alt="'+$base+'"></a><small>Original SHA-256 &nbsp; '+$row.sha256+'</small></section>'
 }
 '</body></html>'
)
Write-PtzText $reviewPath ($preview -join [Environment]::NewLine)
$report=@(
 ('Local preview: '+$reviewPath)
 'Verified 12 unique original PNGs, 12 exact crop regions and both reopened ZIP files.'
 'Mapped 11 brief items across 12 views, including dashboard top and bottom. Confirm in Review-crops.html.'
 ('Unmodified screenshots: '+$rawZip)
 ('Original ZIP SHA-256: '+(Get-FileHash -LiteralPath $rawZip -Algorithm SHA256).Hash)
 ('Captions: '+$captionPath)
 ('Cropped derivatives: '+$cropZip)
 ('Crop ZIP SHA-256: '+(Get-FileHash -LiteralPath $cropZip -Algorithm SHA256).Hash)
 ('Reported current Splunk VERSION file value: '+$localVersion)
 'Autopsy 4.23.1 is visible. No numbered Splunk or hosted CyberChef version appears in the screenshots.'
 'Keep originals private. The CyberChef captures include browser tabs and bookmarks.'
)
Write-PtzText (Join-Path $stage 'Verification.txt') ($report -join [Environment]::NewLine)
$report
