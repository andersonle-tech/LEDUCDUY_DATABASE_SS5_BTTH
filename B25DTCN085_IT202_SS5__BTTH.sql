/*
1. Bản vẽ Logic (Mổ xẻ Bẫy Toán Tử)
Nguyên nhân lọt lưới dữ liệu:
Trong SQL, toán tử AND luôn có độ ưu tiên cao hơn toán tử OR. Nếu bạn viết các điều kiện liền nhau mà không gom nhóm, ví dụ:
WHERE Giá_từ_2M_đến_5M AND Trạng_thái_Khác_Hủy AND Note_có_chữ_gấp OR user_id_IS_NULL
Hệ quản trị CSDL sẽ tự động hiểu và thực thi nó như sau:
(Giá_từ_2M_đến_5M AND Trạng_thái_Khác_Hủy AND Note_có_chữ_gấp) OR (user_id_IS_NULL)
Lúc này, bẫy sập xuống. Bất kỳ đơn hàng nào do hệ thống tự sinh (user_id IS NULL) cũng sẽ được trả về, bất chấp việc nó có giá 10 triệu hay đã bị 'CANCELLED'. 
Vế OR phía sau đã phá vỡ hoàn toàn sự chặt chẽ của các vế AND phía trước.
Kĩ thuật khoá bẫy : Dùng dấu () để phân luông cho cấu trúc câu lệnh

Công thức toán học tính OFFSET:
Công thức chuẩn để phân trang là: OFFSET = (Page - 1) * Limit
Yêu cầu lấy Trang 3, Limit 20: OFFSET = (3 - 1) * 20 = 40.
Nghĩa là: Bỏ qua 40 dòng đầu tiên, lấy từ dòng thứ 41 đến 60.

Chặn lỗi ở tầng Backend:
Nếu Client truyền lên Page = 0, Page = -5 hoặc giá trị không phải số (NaN), nếu truyền thẳng vào công thức trên sẽ sinh ra OFFSET âm, gây sập câu lệnh SQL (Syntax Error)
*/
#SOURCE:
create database order_management;
use order_management;

CREATE TABLE orders(
	order_id INT,
	total_amount INT,
	note TEXT,
    user_id INT,
    `status` varchar(10)
);
INSERT INTO orders (order_id, total_amount, note, user_id, `status`) VALUES 
(1, 4500000, 'Giao gấp trong sáng nay', 101, 'ACTIVE'),
(2, 2500000, 'Khách mới', NULL, 'PENDING'),
(3, 10000000, 'Hàng rất gấp!!!', 102, 'ACTIVE'),
(4, 3000000, 'Giao gấp nhé', NULL, 'CANCELLED'),
(5, 1000000, 'Hệ thống tự tạo', NULL, 'ACTIVE'),
(6, 3500000, 'Giao bình thường', 103, 'ACTIVE'),
(7, 5000000, 'Kiểm tra kỹ', NULL, 'SHIPPING'),
(8, 2000000, 'Cần gấp', 104, 'ACTIVE'),
(9, 4200000, 'Làm gấp cho khách', 105, 'ACTIVE'),
(10, 3800000, 'Đơn ảo cần soi', NULL, 'PENDING');
select *,
	case 
		when total_amount > 4000000 then 'Nguy hiểm'
        else 'Bình thường'
        end as 'Alert_Level'
from orders
where 
	total_amount between 2000000 and 5000000
and `status` != 'CANCELLED'
and (note like '%gấp%' OR user_id IS NULL)
order by total_amount DESC
limit 20 offset 0;