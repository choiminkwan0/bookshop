<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<script type="text/javascript">
// 기간별 주문 내역 동적 검색 처리 함수
function search_order_history(fixedSearchPeriod) {
    const formObj = document.createElement("form");
    const i_fixedSearch_period = document.createElement("input");
    
    i_fixedSearch_period.name = "fixedSearchPeriod";
    i_fixedSearch_period.value = fixedSearchPeriod;
    
    formObj.appendChild(i_fixedSearch_period);
    document.body.appendChild(formObj); 
    formObj.method = "get";
    formObj.action = "${contextPath}/mypage/listMyOrderHistory"; // .do 확장자 제거 및 RESTful URI 변경
    formObj.submit();
}

// 주문 취소 처리 요청 함수
function fn_cancel_order(orderId) {
    if (confirm("주문을 취소하시겠습니까?")) {
        const formObj = document.createElement("form");
        const i_order_id = document.createElement("input"); 
        
        i_order_id.name = "orderId"; // 카멜 케이스 파라미터 적용
        i_order_id.value = orderId;
        
        formObj.appendChild(i_order_id);
        document.body.appendChild(formObj); 
        formObj.method = "post";
        formObj.action = "${contextPath}/mypage/cancelOrder"; // .do 제거 및 RESTful URI 변경
        formObj.submit();   
    }
}
</script>

<h3>주문 배송 조회</h3>
<form method="get" action="${contextPath}/mypage/listMyOrderHistory">   
    <table>
        <tbody>
            <tr>
                <td>
                    <input type="radio" name="simple" id="search_simple" checked/> <label for="search_simple">간단조회</label> &nbsp;&nbsp;&nbsp;
                    <input type="radio" name="simple" id="search_day" /> <label for="search_day">일간</label> &nbsp;&nbsp;&nbsp;
                    <input type="radio" name="simple" id="search_month" /> <label for="search_month">월간</label>
                </td>
            </tr>
            <tr>
                <td>
                    <select name="curYear">
                        <c:forEach var="i" begin="0" end="5">
                            <c:choose>
                                <c:when test="${endYear == (endYear - i)}">
                                    <option value="${endYear}" selected>${endYear}</option>
                                </c:when>
                                <c:otherwise>
                                    <option value="${endYear - i}">${endYear - i}</option>
                                </c:otherwise>
                            </c:choose>
                        </c:forEach>
                    </select>년 
                    
                    <select name="curMonth">
                         <c:forEach var="i" begin="1" end="12">
                            <c:choose>
                                <c:when test="${endMonth == i}">
                                    <option value="${i}" selected>${i}</option>
                                </c:when>
                                <c:otherwise>
                                    <option value="${i}">${i}</option>
                                </c:otherwise>
                            </c:choose>
                        </c:forEach>                    
                    </select>월
                    
                    <select name="curDay">
                        <c:forEach var="i" begin="1" end="31">
                            <c:choose>
                                <c:when test="${endDay == i}">
                                    <option value="${i}" selected>${i}</option>
                                </c:when>
                                <c:otherwise>
                                    <option value="${i}">${i}</option>
                                </c:otherwise>
                            </c:choose>
                        </c:forEach>    
                    </select>일 이전 &nbsp;&nbsp;&nbsp;&nbsp; 
                    
                    <a href="javascript:search_order_history('today')">
                       <img src="${contextPath}/image/btn_search_one_day.jpg" alt="당일 조회">
                    </a>
                    <a href="javascript:search_order_history('one_week')">
                       <img src="${contextPath}/image/btn_search_1_week.jpg" alt="1주일 조회">
                    </a>
                    <a href="javascript:search_order_history('two_week')">
                       <img src="${contextPath}/image/btn_search_2_week.jpg" alt="2주일 조회">
                    </a>
                    <a href="javascript:search_order_history('one_month')">
                       <img src="${contextPath}/image/btn_search_1_month.jpg" alt="1개월 조회">
                    </a>
                    <a href="javascript:search_order_history('two_month')">
                       <img src="${contextPath}/image/btn_search_2_month.jpg" alt="2개월 조회">
                    </a>
                    <a href="javascript:search_order_history('three_month')">
                       <img src="${contextPath}/image/btn_search_3_month.jpg" alt="3개월 조회">
                    </a>
                    <a href="javascript:search_order_history('four_month')">
                       <img src="${contextPath}/image/btn_search_4_month.jpg" alt="4개월 조회">
                    </a>
                    &nbsp;까지 조회
                </td>
            </tr>
            <tr>
                <td>
                    <select name="searchCondition">
                        <option value="all" checked>전체</option>
                        <option value="receiver">수령자</option>
                        <option value="orderer">주문자</option>
                        <option value="orderId">주문번호</option>
                    </select>
                    <input type="text" name="searchKeyword" size="30" />  
                    <input type="submit" value="조회"/>
                </td>
            </tr>
            <tr>
                <td>
                    조회한 기간: 
                    <input type="text" size="4" value="${beginYear}" readonly />년
                    <input type="text" size="4" value="${beginMonth}" readonly />월  
                    <input type="text" size="4" value="${beginDay}" readonly />일   
                    &nbsp; ~ &nbsp;
                    <input type="text" size="4" value="${endYear}" readonly />년 
                    <input type="text" size="4" value="${endMonth}" readonly />월    
                    <input type="text" size="4" value="${endDay}" readonly />일                          
                </td>
            </tr>
        </tbody>
    </table>
</form> 

<div class="clear"></div>

<table class="list_view">
    <thead>
        <tr style="background:#33ff00">
            <th class="fixed">주문번호</th>
            <th class="fixed">주문일자</th>
            <th>주문내역</th>
            <th>주문금액/수량</th>
            <th>주문상태</th>
            <th>주문자</th>
            <th>수령자</th>
            <th>주문취소</th>
        </tr>
    </thead>
    <tbody style="text-align: center;">
        <c:choose>
            <c:when test="${empty myOrderHistList}">          
                <tr>
                    <td colspan="8" class="fixed">
                        <strong>주문한 상품이 없습니다.</strong>
                    </td>
                </tr>
            </c:when>
            <c:otherwise> 
                <c:forEach var="item" items="${myOrderHistList}" varStatus="i">
                    <c:choose>
                        <c:when test="${item.order_id != preOrderId}">   
                            <tr>       
                                <td>
                                    <a href="${contextPath}/mypage/order-detail?order_id=${item.order_id}"><strong>${item.order_id}</strong></a>
                                </td>
                                <td>
                                    <strong>${item.pay_order_time}</strong> 
                                </td>
                                <td> 
                                    <strong>
                                        <c:forEach var="item2" items="${myOrderHistList}">
                                            <c:if test="${item.order_id == item2.order_id}">
                                                <a href="${contextPath}/goods/detail?goods_id=${item2.goods_id}">${item2.goods_title}</a><br>
                                            </c:if>   
                                        </c:forEach>
                                    </strong>
                                </td>
                                <td>
                                    <strong>
                                        <c:forEach var="item2" items="${myOrderHistList}">
                                            <c:if test="${item.order_id == item2.order_id}">
                                                ${item2.goods_sales_price * item2.orderGoodsQty}원 / ${item2.orderGoodsQty}개<br>
                                            </c:if>   
                                        </c:forEach>
                                    </strong>
                                </td>
                                <td>
                                    <strong>
                                        <c:choose>
                                            <c:when test="${item.delivery_state == 'delivery_prepared'}">배송준비중</c:when>
                                            <c:when test="${item.delivery_state == 'delivering'}">배송중</c:when>
                                            <c:when test="${item.delivery_state == 'finished_delivering'}">배송완료</c:when>
                                            <c:when test="${item.delivery_state == 'cancel_order'}">주문취소</c:when>
                                            <c:when test="${item.delivery_state == 'returning_goods'}">반품</c:when>
                                        </c:choose>
                                    </strong>
                                </td>
                                <td>
                                    <strong>${item.orderer_name}</strong> 
                                </td>
                                <td>
                                    <strong>${item.receiver_name}</strong>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${item.delivery_state == 'delivery_prepared'}">
                                            <input type="button" onclick="fn_cancel_order('${item.order_id}')" value="주문취소" />
                                        </c:when>
                                        <c:otherwise>
                                            <input type="button" value="주문취소" disabled />
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                            <c:set var="preOrderId" value="${item.order_id}" />
                        </c:when>    
                    </c:choose>      
                </c:forEach>
            </c:otherwise>
        </c:choose>              
    </tbody>
</table>
<div class="clear"></div>