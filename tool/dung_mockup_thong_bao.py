"""Dựng các mockup thông báo TB05-TB14 cho Chương 5, cùng phong cách TB01-TB04.

Khớp bộ hiện có: khung 1560x1900, teal #35746E, đỏ #A53224, nền #F2F4F2.
Không đưa số đo giả vào mẫu: chỗ nào cần con số thì để N, M và nói rõ số lấy
từ phản hồi của hệ điều hành.
"""

import asyncio
import json
import pathlib
import sys

RA = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "/mnt/user-data/outputs")
RA.mkdir(parents=True, exist_ok=True)

# Hai bảng màu. Mặc định là trắng đen: luận văn in ra thường không có màu, và
# bản teal in đen trắng thì nút chính với nền thẻ xám gần bằng nhau.
#   python3 dung_mockup_thong_bao.py <thu_muc>          -> trắng đen
#   python3 dung_mockup_thong_bao.py <thu_muc> mau      -> bản teal cũ
CHE_DO = sys.argv[2] if len(sys.argv) > 2 else "dentrang"

if CHE_DO == "mau":
    TEAL, DO = "#35746E", "#A53224"
    NEN, KEM, XAM, VIEN = "#F2F4F2", "#F8F5ED", "#E7E5DC", "#1F2326"
    MUC, PHU, THAN, NHAT = "#1B2A2D", "#5C696E", "#46545A", "#6E7A7E"
    O1, O2, O3 = "#DCE4E4", "#E9DFCE", "#DBE3E9"
else:
    # Giữ đủ khoảng cách sáng tối để bản in vẫn tách được các lớp: nút chính
    # gần như đen, thẻ trắng, nền ngoài và dải ảnh ở hai mức xám khác nhau.
    TEAL, DO = "#141414", "#141414"
    NEN, KEM, XAM, VIEN = "#F1F1F1", "#FFFFFF", "#E6E6E6", "#141414"
    MUC, PHU, THAN, NHAT = "#111111", "#5A5A5A", "#3C3C3C", "#6B6B6B"
    O1, O2, O3 = "#DADADA", "#E4E4E4", "#CFCFCF"

# (ma, loai, kich hoat, tieu de, than, nut chinh, nut phu)
MAN = [
    (
        "TB05",
        "Thẻ trong màn hình",
        "Hiện khi quyền ảnh ở chế độ giới hạn.",
        "Quyền truy cập giới hạn",
        "Cleanify chỉ có thể xử lý những ảnh bạn đã cho phép truy cập, nên kết "
        "quả không nói gì về phần thư viện còn lại.",
        "Quản lý ảnh được chọn",
        "Để sau",
    ),
    (
        "TB06",
        "Hộp thoại",
        "Hiện khi quay lại app và quyền đã bị thu hồi.",
        "Quyền đọc ảnh đã bị thu hồi",
        "Kết quả của lần quét trước không còn đối chiếu được với thư viện. "
        "Cấp lại quyền trong Cài đặt rồi quét lại.",
        "Mở Cài đặt",
        "Đóng",
    ),
    (
        "TB07",
        "Trạng thái trong màn hình",
        "Hiện khi quét xong mà không nhóm nào đạt mức gom hiện tại.",
        "Chưa tìm thấy nhóm ảnh gần giống",
        "Chưa có nhóm nào với mức gom hiện tại. Đây không phải kết luận rằng "
        "thư viện của bạn không có ảnh trùng.",
        "Đổi mức gom nhóm",
        "Về thư viện",
    ),
    (
        "TB08",
        "Hộp thoại",
        "Hiện khi số ảnh trong thư viện vượt giới hạn một lần quét.",
        "Thư viện vượt giới hạn xử lý",
        "Bản thử nghiệm xử lý tối đa N ảnh mỗi lần quét. Thư viện của bạn nhiều "
        "hơn, nên lần quét này chưa bao phủ toàn bộ.",
        "Quét phần được hỗ trợ",
        "Để sau",
    ),
    (
        "TB09",
        "Thông báo nhanh",
        "Hiện sau khi hệ điều hành xác nhận đã xóa.",
        "Đã dọn N mục",
        "N là số mục hệ điều hành xác nhận đã xóa, không phải số mục đã gửi đi. "
        "Dung lượng trống thực tế do hệ điều hành quyết định.",
        "Xem thư viện",
        "Đóng",
    ),
    (
        "TB10",
        "Hộp thoại",
        "Hiện khi hệ điều hành chỉ xóa được một phần danh sách.",
        "Xóa chưa hết danh sách",
        "Hệ điều hành xác nhận đã xóa N trong M mục. Số mục còn lại vẫn nằm "
        "trong danh sách để bạn kiểm tra hoặc thử lại.",
        "Kiểm tra lại",
        "Đóng",
    ),
    (
        "TB11",
        "Hộp thoại",
        "Hiện khi mọi mục đang chọn đều được bảo vệ.",
        "Không gửi yêu cầu xóa",
        "Tất cả mục đang chọn đều được bảo vệ nên không mục nào đủ điều kiện "
        "dọn. Bỏ bảo vệ trước nếu bạn thực sự muốn xóa.",
        "Xem mục được bảo vệ",
        "Đóng",
    ),
    (
        "TB12",
        "Hộp thoại",
        "Hiện khi một lần đọc dữ liệu không hoàn tất.",
        "Không đọc được danh sách",
        "Lần đọc vừa rồi không hoàn tất. Dữ liệu đang hiển thị được giữ nguyên, "
        "chưa mục nào bị thay đổi.",
        "Thử lại",
        "Về trang chủ",
    ),
    (
        "TB13",
        "Hộp thoại",
        "Hiện khi bấm xuất CSV mà phiên quét chưa có dữ liệu.",
        "Chưa có dữ liệu để xuất",
        "Báo cáo CSV lấy từ kết quả của phiên quét hiện tại. Hãy quét thư viện "
        "trước khi xuất báo cáo.",
        "Quét ảnh",
        "Đóng",
    ),
    (
        "TB14",
        "Hộp thoại",
        "Hiện khi người dùng dừng phiên quét giữa chừng.",
        "Đã dừng phiên quét",
        "Phiên quét dừng theo yêu cầu của bạn. Phần hiển thị chỉ gồm những ảnh "
        "đã xử lý xong trước khi dừng.",
        "Quét lại từ đầu",
        "Xem phần đã quét",
    ),
]


# Trạng thái THẬT trong code hôm nay. Ghi dưới từng mẫu để tờ thiết kế không
# nói ngược với app: phần lớn các mẫu này đã chạy, nhưng dưới dạng thông báo
# nhanh hoặc trạng thái trong màn hình, không phải hộp thoại.
TRANG_THAI = {
    "TB05": ("da", "Đã có trong app — thẻ trong màn Thư viện và Cài đặt"),
    "TB06": ("da", "Đã có trong app — thông báo nhanh khi quay lại app"),
    "TB07": ("da", "Đã có trong app — dòng chữ trong màn Nhóm ảnh, chưa có nút"),
    "TB08": ("de", "Đề xuất — hiện mới chỉ là một dòng chữ lỗi"),
    "TB09": ("da", "Đã có trong app — thông báo nhanh"),
    "TB10": ("da", "Đã có trong app — thông báo nhanh"),
    "TB11": ("da", "Đã có trong app — thông báo nhanh"),
    "TB12": ("da", "Đã có trong app — màn Video lớn và Ảnh màn hình"),
    "TB13": ("da", "Đã có trong app — thông báo nhanh"),
    "TB14": ("de", "Đề xuất — hủy quét hiện không báo gì"),
}


def mot_may(m):
    ma, loai, kich, tieu, than, chinh, phu = m
    return f"""
    <div class="cot">
      <div class="may">
        <div class="notch"></div>
        <div class="trong">
          <div class="gio">9:41</div>
          <div class="ten">Cleanify</div>
          <div class="theXam">
            <div class="tvTieu">Thư viện ảnh</div>
            <div class="tvPhu">Giữ kỷ niệm. Nhẹ thư viện.</div>
          </div>
          <div class="hang">
            <div class="o o1"></div><div class="o o2"></div><div class="o o3"></div>
          </div>
        </div>
        <div class="the">
          <div class="huy">i</div>
          <div class="theTieu">{tieu}</div>
          <div class="theThan">{than}</div>
          <div class="day">
            <div class="nutChinh">{chinh}</div>
            <div class="nutPhu">{phu}</div>
          </div>
        </div>
        <div class="tab"><span>Trang chủ</span><span>Thư viện</span><span>Bộ nhớ</span></div>
      </div>
      <div class="ma">{ma}</div>
      <div class="kich">{loai} · {kich}</div>
      <div class="tt"><span class="{TRANG_THAI[ma][0]}">{TRANG_THAI[ma][1]}</span></div>
    </div>"""


CSS = f"""
* {{ margin:0; padding:0; box-sizing:border-box; }}
body {{ width:1560px; height:1900px; background:{NEN};
  font-family:'Fira Sans','DejaVu Sans',sans-serif; -webkit-font-smoothing:antialiased; }}
.trang {{ padding:86px 96px; }}
h1 {{ font-size:42px; font-weight:800; color:{TEAL}; letter-spacing:.5px; }}
h2 {{ font-size:25px; font-weight:700; color:{DO}; letter-spacing:.4px; margin-top:16px; }}
.hai {{ display:flex; gap:76px; margin-top:74px; }}
.cot {{ flex:1; }}
.may {{ position:relative; height:1330px; border:13px solid {VIEN}; border-radius:68px;
  background:{KEM}; overflow:hidden; }}
.notch {{ position:absolute; top:20px; left:50%; transform:translateX(-50%);
  width:196px; height:26px; background:{VIEN}; border-radius:16px; }}
.trong {{ padding:72px 34px 0; }}
.gio {{ font-size:23px; font-weight:700; color:{MUC}; }}
.ten {{ font-size:45px; font-weight:800; color:{MUC}; margin-top:26px; letter-spacing:-.5px; }}
.theXam {{ margin-top:30px; background:{XAM}; border-radius:22px; padding:24px 26px; }}
.tvTieu {{ font-size:24px; font-weight:700; color:{MUC}; }}
.tvPhu {{ font-size:23px; color:{NHAT}; font-style:italic; margin-top:8px; }}
.hang {{ display:flex; gap:18px; margin-top:26px; }}
.o {{ flex:1; height:120px; border-radius:16px; }}
.o1 {{ background:{O1}; }} .o2 {{ background:{O2}; }} .o3 {{ background:{O3}; }}
.the {{ position:absolute; left:26px; right:26px; top:384px; background:#fff;
  border-radius:30px; padding:34px 36px 36px; box-shadow:0 18px 44px rgba(20,30,32,.10); }}
.huy {{ width:44px; height:44px; border-radius:50%; background:{TEAL}; color:#fff;
  font-size:26px; font-weight:700; display:flex; align-items:center; justify-content:center; }}
.theTieu {{ font-size:33px; font-weight:800; color:{MUC}; margin-top:24px; letter-spacing:-.3px; }}
.theThan {{ font-size:25px; line-height:1.55; color:{THAN}; margin-top:18px; }}
.day {{ margin-top:74px; }}
.nutChinh {{ height:80px; border-radius:16px; background:{TEAL}; color:#fff;
  font-size:26px; font-weight:700; display:flex; align-items:center; justify-content:center; }}
.nutPhu {{ text-align:center; font-size:25px; color:{PHU}; margin-top:26px; }}
.tab {{ position:absolute; left:26px; right:26px; bottom:30px; height:84px; background:{XAM};
  border-radius:22px; display:flex; align-items:center; justify-content:space-around;
  font-size:21px; color:{NHAT}; }}
.ma {{ text-align:center; font-size:28px; font-weight:800; color:{TEAL}; margin-top:34px;
  letter-spacing:.6px; }}
.kich {{ text-align:center; font-size:20px; color:{PHU}; margin-top:10px; line-height:1.45; }}
.tt {{ text-align:center; margin-top:10px; line-height:1.45; }}
.tt span {{ font-size:20px; font-weight:700; display:inline-block; }}
.tt span.da {{ color:{TEAL}; }}
/* Khung thay cho màu: bản in đen trắng vẫn phải tách được "đề xuất" với "đã có". */
.tt span.de {{ color:{DO}; border:2px solid {DO}; border-radius:8px; padding:5px 14px; }}
"""


def mot_trang(cap):
    return f"""<!DOCTYPE html><html lang="vi"><head><meta charset="utf-8">
<style>{CSS}</style></head><body><div class="trang">
<h1>THÔNG BÁO TRONG MÀN HÌNH CLEANIFY</h1>
<h2>MINH HỌA THIẾT KẾ — TRẠNG THÁI TRIỂN KHAI GHI DƯỚI TỪNG MẪU</h2>
<div class="hai">{''.join(mot_may(m) for m in cap)}</div>
</div></body></html>"""


async def main():
    from playwright.async_api import async_playwright

    caps = [MAN[i : i + 2] for i in range(0, len(MAN), 2)]
    ten = []
    async with async_playwright() as pw:
        tb = await pw.chromium.launch(args=["--font-render-hinting=none"])
        tr = await tb.new_page(viewport={"width": 1560, "height": 1900})
        for i, cap in enumerate(caps, start=3):
            html = mot_trang(cap)
            (RA / f"thong-bao-{i}.html").write_text(html, encoding="utf-8")
            await tr.set_content(html)
            await tr.wait_for_timeout(250)
            f = RA / f"thong-bao-{i}.png"
            await tr.screenshot(path=str(f))
            ten.append(f.name)
        await tb.close()

    chu = {}
    for i, cap in enumerate(caps, start=3):
        chu[f"thong-bao-{i}"] = [
            {
                "ma": m[0],
                "loai": m[1],
                "kichHoat": m[2],
                "tieuDe": m[3],
                "than": m[4],
                "trangThai": TRANG_THAI[m[0]][1],
            }
            for m in cap
        ]
    (RA / "thong-bao-chu-thich.json").write_text(
        json.dumps(chu, ensure_ascii=False, indent=1), encoding="utf-8"
    )
    print("\n".join(ten))


asyncio.run(main())
