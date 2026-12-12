from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from html import escape
import math,zipfile
OUT=Path(__file__).resolve().parent
W,H=2200,1400
INK='#1E2934'; GRAY='#596775'; BLUE='#315D78'; LINE='#9BAAB6'; LIGHT='#F1F5F8'; GREEN='#486E61'
class Figure:
 def __init__(self,num,title,subtitle):
  self.im=Image.new('RGB',(W,H),'white');self.d=ImageDraw.Draw(self.im);self.s=[]
 def font(self,n,b=False):return ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial'+(' Bold' if b else '')+'.ttf',n)
 def text(self,x,y,t,n=30,color=INK,b=False,anchor='left'):
  width=self.d.textbbox((0,0),t,font=self.font(n,b))[2]
  if anchor=='center':x-=width/2
  self.d.text((x,y),t,font=self.font(n,b),fill=color)
  self.s.append(f'<text x="{x}" y="{y+n*.92}" font-size="{n}" font-weight="{700 if b else 400}" fill="{color}">{escape(t)}</text>')
 def line(self,pts,col=LINE,w=3,dash=False):
  self.d.line(pts,fill=col,width=w)
  self.s.append(f'<polyline points="'+ ' '.join(f'{x},{y}' for x,y in pts)+f'" fill="none" stroke="{col}" stroke-width="{w}"'+(' stroke-dasharray="10 8"' if dash else '')+'/>')
 def arrow(self,pts,col=BLUE,w=3):
  self.line(pts,col,w);a,b=pts[-2:];ang=math.atan2(b[1]-a[1],b[0]-a[0]);p=[b]+[(b[0]-18*math.cos(ang+v),b[1]-18*math.sin(ang+v)) for v in [-.5,.5]]
  self.d.polygon(p,fill=col);self.s.append('<polygon points="'+' '.join(f'{x},{y}' for x,y in p)+f'" fill="{col}"/>')
 def rect(self,x,y,w,h,fill='white',stroke=LINE,dash=False):
  self.d.rectangle((x,y,x+w,y+h),fill=fill,outline=stroke,width=2)
  self.s.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{fill}" stroke="{stroke}" stroke-width="2"'+(' stroke-dasharray="10 8"' if dash else '')+'/>')
 def wrap(self,t,width,n=30,b=False):
  lines=[];cur=''
  for word in t.split():
   nxt=(cur+' '+word).strip()
   if self.d.textbbox((0,0),nxt,font=self.font(n,b))[2]>width and cur:lines.append(cur);cur=word
   else:cur=nxt
  if cur:lines.append(cur)
  return lines
 def box(self,x,y,w,h,title,body=(),fill=LIGHT):
  self.rect(x,y,w,h,fill)
  yy=y+28
  for t in self.wrap(title,w-48,32,True):self.text(x+24,yy,t,32,INK,True);yy+=44
  yy+=12
  for t in body:
   for l in self.wrap(t,w-48,28):
    assert yy+32<y+h,(title,l,yy,y+h)
    self.text(x+24,yy,l,28,GRAY);yy+=38
   yy+=8
 def note(self,t):
  pass
 def save(self,name):
  self.im.crop((40,280,2160,1230)).save(OUT/(name+'.png'),dpi=(300,300))
  (OUT/(name+'.svg')).write_text('<svg xmlns="http://www.w3.org/2000/svg" width="2120" height="950" viewBox="40 280 2120 950"><rect width="2200" height="1400" fill="white"/><g font-family="Arial, sans-serif">'+''.join(self.s)+'</g></svg>')

f=Figure(1,'Bối cảnh hình thành nhu cầu rà soát thư viện ảnh','Từ nguồn phát sinh dữ liệu đến nhu cầu hỗ trợ người dùng đối chiếu.')
for y,h,b in [(325,'Chụp liên tiếp',['Nhiều khung hình của cùng một tình huống']),(590,'Sao chép và chia sẻ',['Cùng ảnh xuất hiện ở nhiều vị trí lưu trữ']),(855,'Lưu phiên bản chỉnh sửa',['Thay đổi kích thước, nén, cắt hoặc màu sắc'])]:
 f.box(100,y,530,205,h,b);f.arrow([(630,y+102),(750,y+102),(750,690),(860,690)])
f.box(860,565,490,250,'Thư viện tích lũy nhiều ảnh liên quan',['Ảnh giống nhau có thể nằm ở những vị trí khác nhau.'])
f.arrow([(1350,690),(1400,690),(1400,565),(1460,565)])
f.box(1460,455,640,220,'Khó khăn khi rà soát thủ công',['Tìm ảnh liên quan, ghi nhớ và so sánh từng ảnh.'])
f.arrow([(1780,675),(1780,760)])
f.box(1460,760,640,260,'Nhu cầu hỗ trợ',['Thu hẹp số ảnh cần xem xét.','Để người dùng quyết định ảnh cần giữ.'],fill='#EEF4F0')
f.note('Sơ đồ khái quát các tình huống sử dụng; không thể hiện thống kê về số lượng ảnh hoặc hành vi người dùng.');f.save('hinh-1-1-boi-canh')

f=Figure(2,'Phân biệt các quan hệ giống nhau giữa ảnh','Ba khái niệm cần xác định trước khi lựa chọn phương pháp và xây dựng nhãn tham chiếu.')
f.box(760,300,680,110,'Quan hệ giữa hai ảnh',[],fill='white')
f.line([(1100,410),(1100,470)]);f.line([(420,470),(1780,470)])
items=[(100,'Trùng dữ liệu',['Nội dung byte của hai tệp giống nhau.'], 'Ví dụ: sao chép nguyên tệp.', 'Kiểm chứng: đối chiếu dữ liệu tệp.'),(790,'Gần trùng thị giác',['Giữ phần lớn nội dung; có biến đổi hoặc khác biệt nhỏ.'],'Ví dụ: nén, cắt hoặc chụp liên tiếp.','Kiểm chứng: tiêu chí thị giác đã định.'),(1480,'Tương đồng ngữ nghĩa',['Cùng chủ đề hoặc loại đối tượng; có thể khác nhiều chi tiết.'],'Ví dụ: hai cảnh biển khác nhau.','Kiểm chứng: mức liên quan nội dung.')]
for x,h,b,e,c in items:
 f.arrow([(x+310,470),(x+310,535)])
 f.box(x,535,620,270,h,b)
 f.box(x,845,620,180,'Tình huống minh họa',[e],fill='white')
 for j,l in enumerate(f.wrap(c,580,27)):f.text(x+20,1075+j*36,l,27,BLUE)
f.note('Các nhánh phân biệt theo mục tiêu đánh giá, không phải ba lớp luôn loại trừ nhau. Ảnh tương đồng không mặc định là ảnh có thể xóa.');f.save('hinh-1-2-phan-biet')

f=Figure(3,'Tổng quan các hướng tiếp cận phát hiện ảnh liên quan','Khảo sát theo cách biểu diễn dữ liệu; lựa chọn cuối cùng cần dựa trên thực nghiệm.')
for i,(h,m,g,l) in enumerate([
 ('Đối chiếu dữ liệu tệp','So sánh byte hoặc hash tệp','Xác định bản sao dữ liệu','Không mô tả mức giống nhau về thị giác.'),
 ('Băm cảm nhận','Ví dụ: pHash và dHash','Tìm ảnh có dấu vân tay thị giác gần nhau','Độ bền trước biến đổi phụ thuộc thuật toán.'),
 ('Biểu diễn học sâu','Ví dụ khảo sát: CLIP, DINOv2, DINOv3','So sánh vector đặc trưng của ảnh','Cần kiểm tra chất lượng và chi phí suy luận.')]):
 y=325+i*300
 f.box(100,y,600,215,h,[m])
 f.arrow([(700,y+107),(795,y+107)])
 f.box(795,y,640,215,'Mục tiêu xem xét',[g],fill='white')
 f.arrow([(1435,y+107),(1530,y+107)])
 f.box(1530,y,570,215,'Giới hạn cần đánh giá',[l],fill='white')
f.note('Tên mô hình là ví dụ nghiên cứu, không hàm ý mô hình nào đã được lựa chọn hoặc có chất lượng cao hơn. Nguồn đối chiếu được ghi trong hướng dẫn kèm bộ hình.');f.save('hinh-1-3-huong-tiep-can')

f=Figure(4,'Phát biểu bài toán ở mức tổng quát','Mô tả đầu vào, nhiệm vụ xử lý và đầu ra; chưa quy định kiến trúc hay mô hình triển khai.')
f.box(100,455,420,260,'Đầu vào',['Tập ảnh trong phạm vi được cấp quyền.','Tiêu chí tương đồng.'])
f.arrow([(520,585),(610,585)])
f.box(610,455,480,260,'Phân tích và so sánh',['Biểu diễn ảnh.','Xác định quan hệ theo tiêu chí.'])
f.arrow([(1090,585),(1180,585)])
f.box(1180,455,420,260,'Đầu ra',['Các cặp hoặc nhóm ảnh có liên quan.'])
f.arrow([(1600,585),(1690,585)])
f.box(1690,455,410,260,'Người dùng xem xét',['Đối chiếu ảnh.','Quyết định giữ hoặc xử lý.'],fill='#EEF4F0')
f.box(610,900,990,180,'Điều kiện cần xét',['Quyền truy cập • Ảnh không đọc được • Tài nguyên thiết bị • Sai lệch phát hiện'],fill='white')
f.arrow([(1105,900),(1105,800),(850,800),(850,715)],col=GRAY)
f.text(100,335,'DỮ LIỆU',25,BLUE,True);f.text(610,335,'NHIỆM VỤ NGHIÊN CỨU',25,BLUE,True);f.text(1690,335,'QUYỀN QUYẾT ĐỊNH',25,BLUE,True)
f.note('Kết quả phát hiện hỗ trợ đối chiếu. Điểm tương đồng không phải xác suất ảnh dư thừa và không tự tạo căn cứ để xóa.');f.save('hinh-1-4-bai-toan')

f=Figure(5,'Ranh giới và phạm vi nghiên cứu','Tập trung vào phát hiện ảnh tương đồng trong điều kiện thiết bị di động.')
f.rect(100,320,1280,850,'white',BLUE)
f.text(135,355,'TRONG PHẠM VI',28,BLUE,True)
f.box(150,440,560,240,'Khảo sát và xác định tiêu chí',['Các giải pháp liên quan.','Các dạng ảnh cần đối chiếu.'])
f.box(770,440,560,240,'Phương pháp và dữ liệu',['Biểu diễn, so sánh và gom nhóm.','Nhãn tham chiếu.'])
f.box(150,740,560,300,'Đánh giá thực nghiệm',['Phát hiện đúng, nhầm và bỏ sót.','Thời gian xử lý, mức dùng bộ nhớ.'])
f.box(770,740,560,300,'Ứng dụng thực nghiệm',['Kiểm tra khả năng vận dụng trên thiết bị.','Hỗ trợ xem xét kết quả.'])
f.arrow([(710,560),(770,560)]);f.arrow([(1050,680),(1050,740)]);f.arrow([(770,890),(710,890)])
f.rect(1460,320,640,850,'#FAFAFA',LINE,True)
f.text(1495,355,'NGOÀI PHẠM VI',28,GRAY,True)
for i,(h,b) in enumerate([('Nền tảng dịch vụ quy mô lớn','Vận hành hạ tầng lưu trữ và đồng bộ.'),('Chỉnh sửa ảnh chuyên sâu','Công cụ biên tập hình ảnh đầy đủ.'),('Mạng xã hội và chia sẻ','Hệ thống nội dung và tương tác cộng đồng.')]):
 f.box(1500,440+i*225,560,190,h,[b],fill='white')
f.note('Đây là phạm vi nghiên cứu đề xuất, không phải sơ đồ cấu trúc hay tuyên bố về chức năng đã hoàn thành của một ứng dụng.');f.save('hinh-1-5-pham-vi')

f=Figure(6,'Quy trình nghiên cứu và đánh giá thực nghiệm','Tách điều chỉnh phương pháp khỏi đánh giá cuối cùng để hạn chế thiên lệch.')
f.box(100,330,500,170,'Khảo sát tài liệu và giải pháp',['Xác định câu hỏi nghiên cứu.'])
f.arrow([(600,415),(720,415)])
f.box(720,330,620,170,'Định nghĩa tiêu chí và nhãn',['Xác định đơn vị đánh giá: cặp hoặc nhóm.'])
f.arrow([(1340,415),(1460,415)])
f.box(1460,330,640,170,'Chuẩn bị và chia dữ liệu',['Hạn chế ảnh cùng nguồn lọt qua hai tập.'])
f.arrow([(1780,500),(1780,555),(1160,555),(1160,620)])
f.arrow([(1780,555),(1800,555),(1800,620)])
f.box(850,620,620,220,'Tập điều chỉnh',['Chọn phương pháp và tham số.','Sau đó cố định cấu hình.'])
f.box(1550,620,550,220,'Tập đánh giá độc lập',['Không dùng để chọn ngưỡng.','Giữ nguyên nhãn tham chiếu.'],fill='#EEF4F0')
f.arrow([(1160,840),(1160,900),(1420,900),(1420,960)])
f.line([(1825,840),(1825,900),(1420,900)],BLUE,3)
f.box(850,960,1250,230,'Đánh giá và phân tích giới hạn',['Chất lượng: đúng, nhầm, bỏ sót; chỉ số phù hợp với đơn vị đánh giá.','Hiệu năng: thời gian, bộ nhớ và điều kiện thiết bị.'],fill='white')
f.box(100,620,630,370,'Nguyên tắc đối chiếu',['Sử dụng cùng dữ liệu đánh giá.','Ghi cấu hình và điều kiện đo.','Phân tích cả trường hợp sai.','Không chọn ví dụ thuận lợi để kết luận.'],fill='white')
f.note('Nhãn tham chiếu được xây dựng độc lập với gợi ý của phương pháp. Quy trình này là thiết kế nghiên cứu, chưa thể hiện kết quả thực nghiệm.');f.save('hinh-1-6-phuong-phap')
print('Generated 6 PNG + 6 SVG diagrams.')
