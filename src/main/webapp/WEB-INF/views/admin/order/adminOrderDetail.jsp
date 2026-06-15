<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="contextPath" value="${pageContext.request.contextPath}" />
<c:set var="orderList" value="${orderMap.orderList}" />
<c:set var="deliveryInfo" value="${orderMap.deliveryInfo}" />
<c:set var="orderer" value="${orderMap.orderer}" />

<script type="text/javascript">
// 배송 상태 실시간 변경 함수 (메인 레이아웃과 ID 충돌 방지 버전)
function fn_modify_order_state(order_id, select_id){
    var target_id = select_id ? select_id : "s_delivery_state";
    var s_delivery_state = document.getElementById(target_id);
    if(!s_delivery_state) {
        alert("배송 상태 선택 요소를 찾을 수 없습니다.");
        return;
    }
    
    var index = s_delivery_state.selectedIndex;   
    var value = s_delivery_state[index].value;    
    
    $.ajax({
        type : "post",
        async : true, 
        url : "${contextPath}/admin/order/modifyDeliveryState.do",
        data : {
            "order_id" : order_id,
            "delivery_state" : value
        },
        success : function(data, textStatus) {
            if(data && data.trim() == 'mod_success'){
                alert("주문 정보를 수정했습니다.");
                location.href = "${contextPath}/admin/order/orderDetail.do?order_id=" + order_id;
            } else if(data && data.trim() == 'failed'){
                alert("다시 시도해 주세요.");   
            }
        },
        error : function(data, textStatus) {
            alert("통신 중 에러가 발생했습니다.");
        }
    });      
}
</script>

<c:choose>
    <c:when test="${not empty orderList}">
        
        <h1>1. 주문 상세정보</h1>
        <table class="list_view">
            <tbody style="text-align: center;">
                <tr style="background: #33ff00;">
                    <td>주문번호</td>
                    <td colspan="2" class="fixed">주문상품명</td>
                    <td>수량</td>
                    <td>주문금액</td>
                    <td>배송비</td>
                    <td>예상적립금</td>
                    <td>주문금액합계</td>
                </tr>
                
                <c:forEach var="item" items="${orderList}">
                    <tr>
                        <td>${item.order_id}</td>
                        <td class="goods_image">
                            <a href="${contextPath}/goods/goodsDetail.do?goods_id=${item.goods_id}">
                                <img style="width: 75px; border: 0;" alt="상품 이미지" src="${contextPath}/thumbnails.do?goods_id=${item.goods_id}&fileName=${item.goods_fileName}">
                            </a>
                        </td>
                        <td>
                            <h2>
                                <a href="${contextPath}/goods/goodsDetail.do?goods_id=${item.goods_id}">${item.goods_title}</a>
                            </h2>
                        </td>
                        <td><h2>${item.order_goods_qty}개</h2></td>
                        <td><h2>${item.order_goods_qty * item.goods_sales_price}원 (10% 할인)</h2></td>
                        <td><h2>0원</h2></td>
                        <td><h2>${1500 * item.order_goods_qty}원</h2></td>
                        <td><h2>${item.order_goods_qty * item.goods_sales_price}원</h2></td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
        
        <div class="clear"></div>
        <form name="frm_delivery_list">    
            <br><br>
            
            <h1>2. 배송지 정보</h1>
            <div class="detail_table">
                <table>
                    <tbody>
                        <tr class="dot_line">
                            <td class="fixed_join">배송방법</td>
                            <td>${deliveryInfo.delivery_method}</td>
                        </tr>
                        <tr class="dot_line">
                            <td class="fixed_join">받으실 분</td>
                            <td>${deliveryInfo.receiver_name}</td>
                        </tr>
                        <tr class="dot_line">
                            <td class="fixed_join">휴대폰번호</td>
                            <td>${deliveryInfo.receiver_hp}</td>
                        </tr>
                        <tr class="dot_line">
                            <td class="fixed_join">주소</td>
                            <td>${deliveryInfo.delivery_address}</td>
                        </tr>
                        <tr class="dot_line">
                            <td class="fixed_join">배송 메시지</td>
                            <td>${deliveryInfo.delivery_message}</td>
                        </tr>
                        <tr class="dot_line">
                            <td class="fixed_join">선물 포장</td>
                            <td>${deliveryInfo.gift_wrapping}</td>
                        </tr>
                    </tbody>
                </table>
            </div>
            
            <div>
                <br><br>
                <h2>주문고객</h2>
                <table>
                    <tbody>
                        <tr class="dot_line">
                            <td style="width: 150px;"><strong>이름</strong></td>
                            <td><input type="text" value="${orderer.member_name}" size="15" disabled /></td>
                        </tr>
                        <tr class="dot_line">
                            <td><strong>휴대폰번호</strong></td>
                            <td><input type="text" value="${orderer.orderer_hp}" size="15" disabled /></td>
                        </tr>
                        <tr class="dot_line">
                            <td><strong>이메일</strong></td>
                            <td><input type="text" value="${orderer.email1}@${orderer.email2}" size="25" disabled /></td>
                        </tr>
                    </tbody>
                </table>
            </div>
            
            <div class="clear"></div>
            <br><br><br>
            
            <h1>3. 결제정보</h1>
            <div class="detail_table">
                <table>
                    <tbody>
                        <tr class="dot_line">
                            <td class="fixed_join">결제방법</td>
                            <td>${deliveryInfo.pay_method}</td>
                        </tr>
                        <tr class="dot_line">
                            <td class="fixed_join">결제카드</td>
                            <td>${deliveryInfo.card_com_name}</td>
                        </tr>
                        <tr class="dot_line">
                            <td class="fixed_join">할부기간</td>
                            <td>${deliveryInfo.card_pay_month}</td>
                        </tr>
                    </tbody>
                </table>
            </div>
            
            <div class="clear"></div>
            <br><br><br>
            
            <h1>4. 배송상태</h1>
            <div class="detail_table">
                <table>
                    <tbody>
                        <tr class="dot_line">
                            <td>
                                <select name="s_delivery_state" id="s_delivery_state">
                                    <c:choose>
                                        <c:when test="${deliveryInfo.delivery_state == 'delivery_prepared'}">
                                            <option value="delivery_prepared" selected>배송준비중</option>
                                            <option value="delivering">배송중</option>
                                            <option value="finished_delivering">배송완료</option>
                                            <option value="cancel_order">주문취소</option>
                                            <option value="returning_goods">반품</option>
                                        </c:when>
                                        <c:when test="${deliveryInfo.delivery_state == 'delivering'}">
                                            <option value="delivery_prepared">배송준비중</option>
                                            <option value="delivering" selected>배송중</option>
                                            <option value="finished_delivering">배송완료</option>
                                            <option value="cancel_order">주문취소</option>
                                            <option value="returning_goods">반품</option>
                                        </c:when>
                                        <c:when test="${deliveryInfo.delivery_state == 'finished_delivering'}">
                                            <option value="delivery_prepared">배송준비중</option>
                                            <option value="delivering">배송중</option>
                                            <option value="finished_delivering" selected>배송완료</option>
                                            <option value="cancel_order">주문취소</option>
                                            <option value="returning_goods">반품</option>
                                        </c:when>
                                        <c:when test="${deliveryInfo.delivery_state == 'cancel_order'}">
                                            <option value="delivery_prepared">배송준비중</option>
                                            <option value="delivering">배송중</option>
                                            <option value="finished_delivering">배송완료</option>
                                            <option value="cancel_order" selected>주문취소</option>
                                            <option value="returning_goods">반품</option>
                                        </c:when>
                                        <c:when test="${deliveryInfo.delivery_state == 'returning_goods'}">
                                            <option value="delivery_prepared">배송준비중</option>
                                            <option value="delivering">배송중</option>
                                            <option value="finished_delivering">배송완료</option>
                                            <option value="cancel_order">주문취소</option>
                                            <option value="returning_goods" selected>반품</option>
                                        </c:when>
                                    </c:choose>
                                </select> 
                                <input type="hidden" name="h_delivery_state" value="${deliveryInfo.delivery_state}" />
                            </td>
                            <td style="width: 10%;">
                                <input type="button" value="배송수정" onClick="fn_modify_order_state('${deliveryInfo.order_id}', 's_delivery_state')"/>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </form> 
        
        <div class="clear"></div>
        <br><br><br><br><br>
        
        <a href="${contextPath}/main/main.do"> 
            <img style="width: 75px; border: 0;" alt="쇼핑계속하기" src="${contextPath}/resources/image/btn_shoping_continue.jpg">
        </a>
        <div class="clear"></div>
        
    </c:when>
    <c:otherwise>
        <script type="text/javascript">
            alert("해당 주문 상세 내역을 불러올 수 없습니다.");
            history.back();
        </script>
    </c:otherwise>
</c:choose>