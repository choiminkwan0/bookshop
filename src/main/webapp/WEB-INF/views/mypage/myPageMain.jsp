<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<script type="text/javascript">
// 페이지 로드 시 알림 메시지 처리
window.addEventListener('DOMContentLoaded', function() {
    if ("${message}" === "cancel_order") {
        alert("주문을 취소했습니다.");
    }
});

// 주문 취소 처리 요청 함수 (함수명 통일: fn_cancel_order)
function fn_cancel_order(orderId) {
    if (confirm("주문을 취소하시겠습니까?")) {
        const formObj = document.createElement("form");
        const i_order_id = document.createElement("input"); 
        
        i_order_id.name = "order_id"; // 컨트롤러의 @RequestParam 이름과 일치
        i_order_id.value = orderId;
        
        formObj.appendChild(i_order_id);
        document.body.appendChild(formObj); 
        formObj.method = "post";
        formObj.action = "${contextPath}/mypage/cancelOrder"; // 컨트롤러 매핑 주소와 일치
        formObj.submit();   
    }
}
</script>
<div id="container" class="my_page_main_container">

    <h1>최근주문내역
        <a href="${contextPath}/mypage/listMyOrderGoods">
            <img src="${contextPath}/image/btn_more_see.jpg" alt="주문내역 더보기">
        </a> 
    </h1>
    
    <table class="list_view">
        <thead>
            <tr style="background:#33ff00; font-weight: bold;">
                <th>주문번호</th>
                <th>주문일자</th>
                <th>주문상품</th>
                <th>주문상태</th>
                <th>주문취소</th>
            </tr>
        </thead>
        <tbody style="text-align: center;">
            <c:choose>
                <c:when test="${empty myOrderList}">
                    <tr>
                        <td colspan="5" class="fixed">
                            <strong>주문한 상품이 없습니다.</strong>
                        </td>
                    </tr>
                </c:when>
                <c:otherwise>
                    <c:set var="preOrderId" value="" />
                    
                    <c:forEach var="item" items="${myOrderList}" varStatus="i">
                        <c:if test="${preOrderId != item.order_id}">
                            
                            <c:choose>
                                <c:when test="${item.delivery_state == 'delivery_prepared'}">
                                    <c:set var="rowBg" value="background-color: #e6ffed;" /> </c:when>
                                <c:when test="${item.delivery_state == 'finished_delivering'}">
                                    <c:set var="rowBg" value="background-color: #f6f8fa;" /> </c:when>
                                <c:otherwise>
                                    <c:set var="rowBg" value="background-color: #fff8eb;" /> </c:otherwise>
                            </c:choose>
                            
                            <tr style="${rowBg}">
                                <td>
                                    <a href="${contextPath}/mypage/findMyOrderInfo?order_id=${item.order_id}"><strong>${item.order_id}</strong></a>
                                </td>
                                <td><span>${item.pay_order_time}</span></td>
                                <td style="text-align: left; padding-left: 10px;">
                                    <strong>
                                        <c:forEach var="subItem" items="${myOrderList}">
                                            <c:if test="${item.order_id == subItem.order_id}">
                                                <a href="${contextPath}/goods/detail?goods_id=${subItem.goods_id}">${subItem.goods_title} / ${subItem.order_goods_qty}개</a><br>
                                            </c:if>   
                                        </c:forEach>
                                    </strong>
                                </td>
                                <td>
                                    <strong>
                                        <c:choose>
                                            <c:when test="${item.delivery_state == 'delivery_prepared'}"><span style="color: green;">배송준비중</span></c:when>
                                            <c:when test="${item.delivery_state == 'delivering'}"><span style="color: orange;">배송중</span></c:when>
                                            <c:when test="${item.delivery_state == 'finished_delivering'}"><span style="color: #666;">배송완료</span></c:when>
                                            <c:when test="${item.delivery_state == 'cancel_order'}"><span style="color: red;">주문취소</span></c:when>
                                            <c:when test="${item.delivery_state == 'returning_goods'}"><span style="color: purple;">반품완료</span></c:when>
                                        </c:choose>
                                    </strong>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${item.delivery_state == 'delivery_prepared'}">
                                            <input type="button" onclick="fn_cancel_order('${item.order_id}')" value="주문취소" style="cursor:pointer; padding: 2px 8px;" />
                                        </c:when>
                                        <c:otherwise>
                                            <input type="button" value="주문취소" disabled style="color: #ccc;" />
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:if>
                        <c:set var="preOrderId" value="${item.order_id}" />
                    </c:forEach>
                </c:otherwise>
            </c:choose>        
        </tbody>
    </table>
    
    <br><br><br>    
    
    <h1>계좌내역
        <a href="#">
            <img src="${contextPath}/image/btn_more_see.jpg" alt="계좌내역 더보기" />
        </a>
    </h1>
    <table style="width: 100%; border-collapse: separate; border-spacing: 15px; background-color: #fafafa; border: 1px solid #eee; padding: 10px;">
        <tbody>
            <tr>
                <td>예치금 &nbsp;&nbsp; <strong style="color: #0066ff;">10,000원</strong></td>
                <td>쇼핑머니 &nbsp;&nbsp; <strong style="color: #0066ff;">9,000원</strong></td>
            </tr>
            <tr>
                <td>쿠폰 &nbsp;&nbsp; <strong style="color: red;">6,000원</strong></td>
                <td>포인트 &nbsp;&nbsp; <strong style="color: green;">2,000원</strong></td>
            </tr>
            <tr>
                <td>상품권 &nbsp;&nbsp; <strong>4,000원</strong></td>
                <td>디지털머니 &nbsp;&nbsp; <strong>9,000원</strong></td>
            </tr>
        </tbody>
    </table>
    
    <br><br><br>    
    
    <h1>나의 정보
        <a href="${contextPath}/mypage/myDetailInfo">
            <img src="${contextPath}/image/btn_more_see.jpg" alt="내정보 더보기" />
        </a>
    </h1>
    <table style="width: 100%; border-collapse: separate; border-spacing: 15px; border: 1px solid #eee; padding: 10px;">
        <tbody>
            <tr>
                <td style="width: 15%; font-weight: bold; color: #555;">이메일</td>
                <td><strong>${memberInfo.email1}@${memberInfo.email2}</strong></td>
            </tr>
            <tr>
                <td style="font-weight: bold; color: #555;">휴대폰번호</td>
                <td>
                    <strong>${not empty memberInfo.hp1 ? memberInfo.hp1 : '010'}-${memberInfo.hp2}-${memberInfo.hp3}</strong>
                </td>
            </tr>
            <tr>
                <td style="vertical-align: top; font-weight: bold; color: #555;">주소</td>
                <td style="line-height: 1.6;">
                    <span style="color: #888; font-size: 13px;">도로명:</span> &nbsp;<strong>${memberInfo.roadAddress}</strong><br>
                    <span style="color: #888; font-size: 13px;">지번:</span> &nbsp;<strong>${memberInfo.jibunAddress}</strong> 
                </td>
            </tr>
        </tbody>
    </table>

</div>

<div class="clear" style="clear: both;"></div>