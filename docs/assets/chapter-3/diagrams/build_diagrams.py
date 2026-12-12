from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
from html import escape
import math,zipfile
O=Path(__file__).resolve().parent; O.mkdir(parents=True,exist_ok=True)
INK='#253340';BLUE='#315D78';LINE='#718695';PALE='#F0F5F8';GREEN='#EDF4F0'
class F:
 def __init__(self,w=2400,h=1600):
  self.w=w;self.h=h;self.im=Image.new('RGB',(w,h),'white');self.d=ImageDraw.Draw(self.im);self.s=[]
 def font(self,n,b=False):return ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial'+(' Bold' if b else '')+'.ttf',n)
 def line(self,p,c=LINE,dash=False):
  if dash:
   for a,b in zip(p,p[1:]):
    l=math.dist(a,b)
    for i in range(0,int(l),22):
     q=[(a[0]+(b[0]-a[0])*t/l,a[1]+(b[1]-a[1])*t/l) for t in [i,min(i+12,l)]];self.d.line(q,fill=c,width=3)
  else:self.d.line(p,fill=c,width=3)
  self.s.append('<polyline points="'+' '.join(f'{x},{y}' for x,y in p)+f'" fill="none" stroke="{c}" stroke-width="3"'+(' stroke-dasharray="12 10"' if dash else '')+'/>')
 def arrow(self,p,dash=False):
  self.line(p,BLUE,dash);a,b=p[-2:];v=math.atan2(b[1]-a[1],b[0]-a[0]);q=[b]+[(b[0]-17*math.cos(v+t),b[1]-17*math.sin(v+t)) for t in [-.45,.45]];self.d.polygon(q,fill=BLUE);self.s.append('<polygon points="'+' '.join(f'{x},{y}' for x,y in q)+f'" fill="{BLUE}"/>')
 def shape(self,kind,xy,fill='white'):
  x,y,w,h=xy
  if kind=='rect':self.d.rectangle((x,y,x+w,y+h),fill=fill,outline=LINE,width=3);self.s.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{fill}" stroke="{LINE}" stroke-width="3"/>')
  elif kind=='ellipse':self.d.ellipse((x,y,x+w,y+h),fill=fill,outline=LINE,width=3);self.s.append(f'<ellipse cx="{x+w/2}" cy="{y+h/2}" rx="{w/2}" ry="{h/2}" fill="{fill}" stroke="{LINE}" stroke-width="3"/>')
  else:
   q=[(x+w/2,y),(x+w,y+h/2),(x+w/2,y+h),(x,y+h/2)];self.d.polygon(q,fill=fill);self.line(q+[q[0]]);self.s.append('<polygon points="'+' '.join(f'{a},{b}' for a,b in q)+f'" fill="{fill}" stroke="{LINE}" stroke-width="3"/>')
 def wrap(self,t,n,width,b=False):
  out=[]
  for part in t.split('\n'):
   cur=''
   for word in part.split():
    q=(cur+' '+word).strip()
    if self.d.textlength(q,font=self.font(n,b))>width and cur:out.append(cur);cur=word
    else:cur=q
   out.append(cur)
  return out
 def text(self,x,y,t,n=32,b=False,center=False):
  font=self.font(n,b);ww=self.d.textlength(t,font=font);x=x-ww/2 if center else x
  assert x>=0 and x+ww<=self.w+2,(t,x,ww)
  self.d.text((x,y),t,font=font,fill=INK);self.s.append(f'<text x="{x}" y="{y+n*.94}" font-size="{n}" font-weight="{700 if b else 400}" fill="{INK}">{escape(t)}</text>')
 def box(self,x,y,w,h,t,n=32,kind='rect',fill=PALE,b=False):
  self.shape(kind,(x,y,w,h),fill);ls=self.wrap(t,n,w-(90 if kind=='diamond' else 42),b);lh=n*1.35
  assert len(ls)*lh<=h-16,(t,h,ls)
  yy=y+(h-len(ls)*lh)/2
  for l in ls:self.text(x+w/2,yy,l,n,b,True);yy+=lh
 def actor(self,x,y,label):
  self.shape('ellipse',(x-30,y,60,60));self.line([(x,y+60),(x,y+160)]);self.line([(x-65,y+95),(x+65,y+95)]);self.line([(x,y+160),(x-60,y+235)]);self.line([(x,y+160),(x+60,y+235)]);self.text(x,y+255,label,32,True,True)
 def save(self,name):
  self.im.save(O/(name+'.png'),dpi=(300,300));(O/(name+'.svg')).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{self.h}" viewBox="0 0 {self.w} {self.h}"><rect width="100%" height="100%" fill="white"/><g font-family="Arial, sans-serif">'+''.join(self.s)+'</g></svg>');p=self.im.copy();p.thumbnail((1200,900));p.save('/tmp/'+name+'.png')
# Use cases
f=F(2400,1650);f.shape('rect',(500,80,1390,1470));f.text(1195,105,'Cleanify',40,True,True);f.actor(215,670,'Người dùng');f.actor(2170,670,'Hệ điều hành')
labels=['Cấp quyền truy cập ảnh','Quét và gom nhóm ảnh','Tạm dừng / tiếp tục / hủy','Xem và đối chiếu nhóm','Điều chỉnh độ nhạy','Bảo vệ ảnh cần giữ','Xác nhận dọn ảnh','Xem lần quét gần nhất','Tổ chức album nội bộ']
for i,t in enumerate(labels):
 y=190+i*145;f.line([(285,800),(400,800),(400,y+55),(740,y+55)]);f.box(740,y,900,110,t,32,'ellipse','white')
for i in [0,1,6]:
 y=190+i*145;f.line([(1640,y+55),(1990,y+55),(1990,800),(2100,800)])
f.save('hinh-3-1-use-case')
# Activity
f=F(2400,1850)
f.box(800,50,800,95,'Bắt đầu quét',34,'ellipse',GREEN)
f.arrow([(1200,145),(1200,195)]);f.box(850,195,700,170,'Có quyền truy cập?',31,'diamond')
f.arrow([(850,280),(350,280),(350,440)]);f.text(575,235,'Không',29,center=True);f.box(70,440,560,120,'Hướng dẫn cấp quyền',31)
f.arrow([(1200,365),(1200,425)]);f.text(1260,375,'Có / giới hạn',28);f.box(800,425,800,100,'Đọc tập ảnh được cấp quyền',32)
f.arrow([(1200,525),(1200,585)]);f.box(850,585,700,170,'Số ảnh > 2.000?',31,'diamond')
f.arrow([(1550,670),(1990,670),(1990,810)]);f.text(1740,625,'Có',29);f.box(1730,810,520,120,'Thông báo vượt giới hạn',30)
f.arrow([(1200,755),(1200,815)]);f.text(1260,765,'Không',29);f.box(800,815,800,110,'Xử lý từng lô 4 ảnh',32)
f.arrow([(1200,925),(1200,985)]);f.box(850,985,700,170,'Có đặc trưng đệm hợp lệ?',30,'diamond')
f.arrow([(850,1070),(380,1070),(380,1215)]);f.text(600,1025,'Có',29);f.box(80,1215,600,120,'Tái sử dụng đặc trưng',31)
f.arrow([(1550,1070),(1990,1070),(1990,1215)]);f.text(1740,1025,'Không',29);f.box(1690,1215,600,120,'Đọc ảnh → tiền xử lý → DINOv2',30)
f.arrow([(380,1335),(380,1430),(1200,1430)]);f.arrow([(1990,1335),(1990,1430),(1200,1430)]);f.arrow([(1200,1430),(1200,1490)]);f.box(750,1490,900,115,'Gom nhóm → xử lý ảnh xoay → hoàn thiện',30)
f.arrow([(1200,1605),(1200,1670)]);f.box(750,1670,900,110,'Hiển thị nhóm và số ảnh không đọc được',30,fill=GREEN)
f.save('hinh-3-2-quy-trinh-quet')
# Sequence
f=F(2600,1600);xs=[190,630,1070,1510,1950,2390];names=['Giao diện','ScanService','Thư viện ảnh','FeatureCache','DinoEmbedder','Bộ gom nhóm']
for x,t in zip(xs,names):f.box(x-170,60,340,100,t,29,b=True);f.line([(x,160),(x,1510)],dash=True)
def msg(a,b,y,t,ret=False):
 f.arrow([(xs[a],y),(xs[b],y)],ret);f.text((xs[a]+xs[b])/2,y-44,t,27,center=True)
msg(0,1,235,'Yêu cầu quét');msg(1,2,350,'Xin quyền, đọc tập ảnh');msg(2,1,455,'Phạm vi và danh sách ảnh',True);msg(1,3,570,'Tra đặc trưng theo ID');msg(3,1,675,'Đặc trưng có thể tái sử dụng',True);msg(1,2,790,'Lấy ảnh thiếu dữ liệu đệm');msg(2,1,895,'Dữ liệu ảnh',True);msg(1,4,1010,'Tiền xử lý và suy luận ảnh mới');msg(4,1,1115,'Vector đặc trưng',True);msg(1,5,1230,'Đặc trưng + cấu hình → gom trong isolate');msg(5,1,1335,'Nhóm và báo cáo',True);msg(1,0,1450,'Cập nhật trạng thái, hiển thị nhóm',True)
f.save('hinh-3-3-sequence')
# Architecture
f=F(2400,1600)
f.box(80,80,2240,200,'GIAO DIỆN FLUTTER\nTrang chủ · Thư viện · Nhóm ảnh · Chi tiết · Album · Cài đặt',34,b=True)
f.arrow([(1200,280),(1200,370)]);f.box(650,370,1100,180,'ScanService\nĐiều phối quét, trạng thái, cấu hình và kết quả',34,b=True)
for x,t in [(80,'Truy cập thư viện\nphoto_manager\nQuyền và tài sản ảnh'),(860,'Phân tích ảnh\nDinoEmbedder + ONNX Runtime\nĐặc trưng DINOv2'),(1640,'Gom nhóm trong isolate\nĐặc trưng + thời gian\nĐiều kiện nhập và cắt nhóm')]:
 f.arrow([(1200,550),(1200,620),(x+340,620),(x+340,710)]);f.box(x,710,680,250,t,32)
f.box(80,1170,680,260,'THƯ VIỆN HỆ ĐIỀU HÀNH\nẢnh gốc và thuộc tính\nKhông lưu ảnh gốc trong album nội bộ',31,fill='white')
f.box(860,1170,680,260,'DỮ LIỆU CỤC BỘ\nFeatureCache · Snapshot\nAlbum và thiết lập',32,fill=GREEN)
f.box(1640,1170,680,260,'TÍCH HỢP NỀN TẢNG\nDung lượng · Kích thước tệp\nApple Vision trên iOS',31,fill='white')
f.arrow([(420,960),(420,1170)]);f.arrow([(800,550),(800,1080),(1200,1080),(1200,1170)]);f.arrow([(2320,1300),(2360,1300),(2360,460),(1750,460)])
f.save('hinh-3-4-kien-truc')
# Classes simplified actual
f=F(2500,1650)
def cls(x,y,w,h,name,body):
 f.box(x,y,w,h,'',fill='white');f.box(x,y,w,85,name,32,b=True);yy=y+110
 for t in body:f.text(x+25,yy,t,28);yy+=45
cls(75,100,650,420,'ScanService',['pha, tienDo, nguong','nhom, anhBaoVe','quet() / datNguong()','xoa() / khoiPhuc()'])
cls(925,100,650,420,'PhotoFeatures',['id, taken, screenshot','embedding: Float32List','visual: Float32List','perceptualHash, contentHash?'])
cls(1775,100,650,420,'FeatureCache',['entries: ID → PhotoFeatures','open() / get() / put()','retain() / save()'])
cls(75,1000,650,390,'DinoEmbedder',['load()','embed()','close()'])
cls(925,1000,650,390,'DuplicateGroup',['kind','items: List<DuplicateItem>'])
cls(1775,1000,650,390,'DuplicateItem',['asset','exact, similarity, byModel','modelCosine?, pdqHamming?'])
f.arrow([(725,280),(925,280)],True);f.text(825,230,'sử dụng',26,center=True)
f.arrow([(1775,280),(1575,280)]);f.text(1675,230,'lưu theo ID',26,center=True)
f.arrow([(400,520),(400,1000)],True);f.text(430,735,'gọi suy luận',28)
f.arrow([(725,440),(815,440),(815,1190),(925,1190)]);f.text(825,790,'quản lý',27)
f.line([(1575,1190),(1775,1190)]);f.text(1675,1138,'1 → 2..*',28,center=True)
f.save('hinh-3-5-class')
# Data model
f=F(2400,1600)
f.box(800,650,800,240,'ẢNH TRONG THƯ VIỆN HỆ ĐIỀU HÀNH\nMã tài sản · Dữ liệu ảnh · Quyền truy cập',32,fill=GREEN,b=True)
f.box(80,100,650,300,'BỘ NHỚ ĐỆM ĐẶC TRƯNG\ndac_trung_v1.bin\nID, embedding, thời gian, dấu vân tay',31)
f.box(875,100,650,300,'PHIÊN QUÉT GẦN NHẤT\nlan_quet.json\nẢnh, nhóm, kích thước, ID bảo vệ',31)
f.box(1670,100,650,300,'ALBUM NỘI BỘ\nalbums.json\nid, tên, ngày tạo, danh sách ID ảnh',31)
for x in [405,1200,1995]:
 f.arrow([(x,400),(x,505),(1200,505),(1200,650)])
f.text(1200,555,'Tham chiếu bằng mã ảnh',30,center=True)
f.box(250,1130,800,250,'ẢNH KHÔNG CÒN TRUY CẬP ĐƯỢC\nBị xóa bên ngoài hoặc quyền thay đổi',31,fill='white')
f.box(1350,1130,800,250,'DỮ LIỆU DẪN XUẤT\nXóa đệm không đồng nghĩa xóa ảnh gốc',31,fill='white')
f.arrow([(950,890),(950,990),(650,990),(650,1130)]);f.arrow([(1450,890),(1450,990),(1750,990),(1750,1130)])
f.save('hinh-3-6-du-lieu')
# Deletion normative flow
f=F(2400,1750)
steps=[(70,'Người dùng chọn ảnh để dọn'),(280,'Loại ảnh chọn giữ và ảnh được bảo vệ'),(490,'Áp dụng tùy chọn bảo vệ ảnh yêu thích')]
for y,t in steps:f.box(650,y,1100,120,t,34)
for y in [190,400]:f.arrow([(1200,y),(1200,y+90)])
f.arrow([(1200,610),(1200,685)]);f.box(850,685,700,180,'Người dùng xác nhận?',31,'diamond')
f.arrow([(850,775),(340,775),(340,1020)]);f.text(570,730,'Hủy',29);f.box(60,1020,560,130,'Giữ nguyên ảnh\nQuay lại đối chiếu',31,fill='white')
f.arrow([(1200,865),(1200,940)]);f.text(1270,880,'Đồng ý',29);f.box(750,940,1000,130,'Gửi tập ID đủ điều kiện đến hệ điều hành',31)
f.arrow([(1250,1070),(1250,1145)]);f.box(750,1145,1000,130,'Nhận tập ID thực sự đã xóa',33)
f.arrow([(1250,1275),(1250,1350)]);f.box(750,1350,1000,130,'Chỉ cập nhật các ID được xác nhận',32,fill=GREEN)
f.arrow([(1250,1480),(1250,1555)]);f.box(750,1555,1000,120,'Làm mới nhóm và thống kê liên quan',32)
f.save('hinh-3-7-xoa-anh')
