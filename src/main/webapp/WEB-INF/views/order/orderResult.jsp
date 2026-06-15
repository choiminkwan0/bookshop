<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %> 

<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<div id="container" class="order_result_page">

    <h1>1. 최종 주문 내역서</h1>
    <table class="list_view">
        <tbody style="text-align: center;">
            <tr style="background: #33ff00; font-weight: bold;">
                <td>주문번호</td>
                <td colspan="2" class="fixed">주문상품명</td>
                <td>수량</td>
                <td>주문금액</td>
                <td>배송비</td>
                <td>예상적립금</td>
                <td>주문금액합계</td>
            </tr>
            
            <c:forEach var="item" items="${myOrderList}">
                <tr>
                    <td>${item.orderId}</td>
                    <td class="goods_image">
                        <a href="${contextPath}/goods/detail?goods_id=${item.goods_id}">
                            <img width="75" alt="${item.goods_title}" src="${contextPath}/thumbnails?goods_id=${item.goods_id}&fileName=${item.goods_fileName}">
                        </a>
                    </td>
                    <td>
                        <strong>
                            <a href="${contextPath}/goods/detail?goods_id=${item.goods_id}">${item.goods_title}</a>
                        </strong>
                    </td>
                    <td>${item.orderGoodsQty}개</td>
                    <td>
                        <fmt:formatNumber value="${item.goods_sales_price * 0.9}" type="number" />원<br>
                        <span style="color: #888; font-size: 11px;">(10% 할인가 반영)</span>
                    </td>
                    <td>0원 (무료배송)</td>
                    <td>
                        <fmt:formatNumber value="${1500 * item.orderGoodsQty}" type="number" />원
                    </td>
                    <td>
                        <strong style="color: #222;">
                            <fmt:formatNumber value="${item.orderGoodsQty * item.goods_sales_price * 0.9}" type="number" />원
                        </strong>
                    </td>
                </tr>
            </c:forEach>
        </tbody>
    </table>

    <div class="clear"></div>
    <br><br>

    <form name="form_order">
        <h1>2. 배송지 정보</h1>
        <div class="detail_table">
            <table>
                <tbody>
                    <tr class="dot_line">
                        <td class="fixed_join">배송방법</td>
                        <td>${myOrderInfo.deliveryMethod}</td>
                    </tr>
                    <tr class="dot_line">
                        <td class="fixed_join">받으실 분</td>
                        <td>${myOrderInfo.receiverName}</td>
                    </tr>
                    <tr class="dot_line">
                        <td class="fixed_join">휴대폰번호</td>
                        <td>${myOrderInfo.receiverHp1}-${myOrderInfo.receiverHp2}-${myOrderInfo.receiverHp3}</td>
                    </tr>
                    <tr class="dot_line">
                        <td class="fixed_join">유선전화(선택)</td>
                        <td>
                            <c:choose>
                                <c:when test="${empty myOrderInfo.receiverTel1}">등록된 유선전화가 없습니다.</c:when>
                                <c:otherwise>${myOrderInfo.receiverTel1}-${myOrderInfo.receiverTel2}-${myOrderInfo.receiverTel3}</c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                    <tr class="dot_line">
                        <td class="fixed_join">주소</td>
                        <td>${myOrderInfo.deliveryAddress}</td>
                    </tr>
                    <tr class="dot_line">
                        <td class="fixed_join">배송 메시지</td>
                        <td>${myOrderInfo.deliveryMessage}</td>
                    </tr>
                    <tr class="dot_line">
                        <td class="fixed_join">선물 포장 여부</td>
                        <td>${myOrderInfo.giftWrapping}</td>
                    </tr>
                </tbody>
            </table>
        </div>
        
        <br><br>
        
        <h1>3. 주문고객 정보</h1>
        <div class="detail_table">
            <table>
                <tbody>
                    <tr class="dot_line">
                        <td class="fixed_join">고객명</td>
                        <td>
                            <input type="text" value="${orderer.memberName}" size="15" disabled style="background-color: #f5f5f5; border: 1px solid #ccc; padding: 2px 5px;" />
                        </td>
                    </tr>
                    <tr class="dot_line">
                        <td class="fixed_join">핸드폰번호</td>
                        <td>
                            <input type="text" value="${orderer.hp1}-${orderer.hp2}-${orderer.hp3}" size="20" disabled style="background-color: #f5f5f5; border: 1px solid #ccc; padding: 2px 5px;" />
                        </td>
                    </tr>
                    <tr class="dot_line">
                        <td class="fixed_join">이메일 주소</td>
                        <td>
                            <input type="text" value="${orderer.email1}@${orderer.email2}" size="30" disabled style="background-color: #f5f5f5; border: 1px solid #ccc; padding: 2px 5px;" />
                        </td>
                    </tr>
                </tbody>
            </table>
        </div>
        
        <div class="clear"></div>
        <br><br>
        
        <h1>4. 결제정보</h1>
        <div class="detail_table">
            <table>
                <tbody>
                    <tr class="dot_line">
                        <td class="fixed_join">결제방법</td>
                        <td><strong>${myOrderInfo.payMethod}</strong></td>
                    </tr>
                    <tr class="dot_line">
                        <td class="fixed_join">결제카드사</td>
                        <td>${myOrderInfo.cardComName}</td>
                    </tr>
                    <tr class="dot_line">
                        <td class="fixed_join">할부기간</td>
                        <td>
                            <c:choose>
                                <c:when test="${myOrderInfo.cardPayMonth == '0' || myOrderInfo.cardPayMonth == '일시불'}">일시불</c:when>
                                <c:otherwise>${myOrderInfo.cardPayMonth}개월</c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </tbody>
            </table>
        </div>
    </form>

    <div class="clear"></div>
    <br><br>

    <div style="text-align: center; margin-bottom: 40px;">
        <a href="${contextPath}/main/main"> 
            <img width="120" alt="쇼핑 계속하기" src="${contextPath}/image/btn_shoping_continue.jpg">
        </a>
    </div>
    <div class="clear"></div>

</div>