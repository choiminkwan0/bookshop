<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %> 
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />
<c:set var="goods" value="${goodsMap.goods}" />
<c:set var="imageList" value="${goodsMap.imageList}" />

<%
    pageContext.setAttribute("crcn", "\n");
    pageContext.setAttribute("br", "<br/>");
%>  

<input type="hidden" name="isLogOn" id="isLogOn" value="${isLogOn}"/>

<style>
#layer {
	z-index: 2;
	position: absolute;
	top: 0px;
	left: 0px;
	width: 100%;
}

#popup {
	z-index: 3;
	position: fixed;
	text-align: center;
	left: 50%;
	top: 45%;
	width: 300px;
	height: 200px;
	background-color: #ccffff;
	border: 3px solid #87cb42;
}

#close {
	z-index: 4;
	float: right;
}
</style>

<script type="text/javascript">
	function add_cart(goods_id) {
    $.ajax({
        type : "post",
        url : "${contextPath}/cart/add",
        data : {
            goods_id: goods_id,
            cart_goods_qty: document.getElementById("order_goods_qty").value // 수량 값 추가
        },
        success : function(data, textStatus) {
            if(data.trim() == 'add_success'){
                imagePopup('open', '.layer01'); 
            } else if(data.trim() == 'already_existed'){
                alert("이미 카트에 등록된 상품입니다."); 
            } else if(data.trim() == 'not_logged_in') { 
                alert("로그인 후 이용 가능합니다.");
                location.href = "${contextPath}/member/loginForm";
            }
        },
        error : function(xhr, status, error) { 
            console.error("상태: " + status + ", 에러: " + error);
            alert("서버 통신 중 에러가 발생했습니다.");
        }
    });
}

	function imagePopup(type) {
		if (type == 'open') {
			// 팝업창을 연다.
			jQuery('#layer').attr('style', 'visibility:visible');

			// 페이지를 가리기위한 레이어 영역의 높이를 페이지 전체의 높이와 같게 한다.
			jQuery('#layer').height(jQuery(document).height());
		}

		else if (type == 'close') {

			// 팝업창을 닫는다.
			jQuery('#layer').attr('style', 'visibility:hidden');
		}
	}
	
function fn_order_each_goods(goods_id,goods_title,goods_sales_price,fileName){
	var _isLogOn=document.getElementById("isLogOn");
	var isLogOn=_isLogOn.value;
	
	 if (isLogOn == "false" || isLogOn == '') {
        alert("로그인 후 주문이 가능합니다!!!");
        location.href = "${contextPath}/member/loginForm"; // 로그인 페이지로 이동 추가
        return;
    } 
	
	
		var total_price,final_total_price;
		var order_goods_qty=document.getElementById("order_goods_qty");
		
		var formObj=document.createElement("form");
		var i_goods_id = document.createElement("input"); 
    var i_goods_title = document.createElement("input");
    var i_goods_sales_price=document.createElement("input");
    var i_fileName=document.createElement("input");
    var i_order_goods_qty=document.createElement("input");
    
    i_goods_id.name="goods_id";
    i_goods_title.name="goods_title";
    i_goods_sales_price.name="goods_sales_price";
    i_fileName.name="goods_fileName";
    i_order_goods_qty.name="order_goods_qty";
    
    i_goods_id.value=goods_id;
    i_order_goods_qty.value=order_goods_qty.value;
    i_goods_title.value=goods_title;
    i_goods_sales_price.value=goods_sales_price;
    i_fileName.value=fileName;
    
    formObj.appendChild(i_goods_id);
    formObj.appendChild(i_goods_title);
    formObj.appendChild(i_goods_sales_price);
    formObj.appendChild(i_fileName);
    formObj.appendChild(i_order_goods_qty);

    document.body.appendChild(formObj); 
    formObj.method="post";
    formObj.action="${contextPath}/order/orderEachGoods.do";
    formObj.submit();
	}	
</script>

<hgroup>
    <h1>컴퓨터와 인터넷</h1>
    <h2>국내외 도서 &gt; 컴퓨터와 인터넷 &gt; 웹 개발</h2>
    <h3>${goods.goods_title}</h3>
    <h4>${goods.goods_writer} &nbsp; 저 | ${goods.goods_publisher}</h4>
</hgroup>

<div id="goods_image">
    <figure>
        <img alt="${goods.goods_title}" src="${contextPath}/thumbnails?goods_id=${goods.goods_id}&fileName=${goods.goods_fileName}">
    </figure>
</div>

<div id="detail_table">
    <table>
        <tbody>
            <tr>
                <td class="fixed">정가</td>
                <td class="active">
                    <span>
                        <fmt:formatNumber value="${goods.goods_price}" type="number" var="goodsPriceFormatted" />
                        ${goodsPriceFormatted}원
                    </span>
                </td>
            </tr>
            <tr class="dot_line">
                <td class="fixed">판매가</td>
                <td class="active">
                    <span>
                        <fmt:formatNumber value="${goods.goods_sales_price}" type="number" var="salesPriceFormatted" />
                        ${salesPriceFormatted}원 (10% 할인)
                    </span>
                </td>
            </tr>
            <tr>
                <td class="fixed">포인트적립</td>
                <td class="active">${goods.goods_point}P (10% 적립)</td>
            </tr>
            <tr>
                <td class="fixed">발행일</td>
                <td class="fixed">
                    <c:set var="pubDate" value="${goods.goods_published_date}" />
                    <c:set var="arr" value="${fn:split(pubDate, ' ')}" />
                    <c:out value="${arr[0]}" />
                </td>
            </tr>
            <tr>
                <td class="fixed">페이지 수</td>
                <td class="fixed">${goods.goods_total_page}쪽</td>
            </tr>
            <tr>
                <td class="fixed">ISBN</td>
                <td class="fixed">${goods.goods_isbn}</td>
            </tr>
        </tbody>
    </table>
    <div class="qty_select">
        수량: 
        <select id="order_goods_qty">
            <c:forEach var="i" begin="1" end="10">
                <option value="${i}">${i}</option>
            </c:forEach>
        </select>
    </div>
    
    <ul>
        <li><a class="buy" href="javascript:fn_order_each_goods('${goods.goods_id}','${goods.goods_title}','${goods.goods_sales_price}','${goods.goods_fileName}');">구매하기</a></li>
        <li><a class="cart" href="javascript:add_cart('${goods.goods_id}')">장바구니</a></li>
    </ul>
</div>

<div class="clear"></div>

<div id="container">
    <ul class="tabs">
        <li><a href="#tab1">책소개</a></li>
        <li><a href="#tab2">저자소개</a></li>
        <li><a href="#tab3">책목차</a></li>
        <li><a href="#tab4">출판사서평</a></li>
        <li><a href="#tab5">추천사</a></li>
    </ul>
    
    <div class="tab_container">
        <div class="tab_content" id="tab1">
            <h4>책소개</h4>
            <p>${fn:replace(goods.goods_intro, crcn, br)}</p>
            <c:forEach var="image" items="${imageList}">
                <img src="${contextPath}/download?goods_id=${goods.goods_id}&fileName=${image.fileName}" alt="상세이미지">
            </c:forEach>
        </div>
        <div class="tab_content" id="tab2">
            <h4>저자소개</h4>
            <div class="writer">저자 : ${goods.goods_writer}</div>
            <p>${fn:replace(goods.goods_writer_intro, crcn, br)}</p> 
        </div>
        <div class="tab_content" id="tab3">
            <h4>책목차</h4>
            <p>${fn:replace(goods.goods_contents_order, crcn, br)}</p> 
        </div>
        <div class="tab_content" id="tab4">
            <h4>출판사서평</h4>
            <p>${fn:replace(goods.goods_publisher_comment, crcn, br)}</p> 
        </div>
        <div class="tab_content" id="tab5">
            <h4>추천사</h4>
            <p>${fn:replace(goods.goods_recommendation, crcn, br)}</p>
        </div>
    </div>
</div>