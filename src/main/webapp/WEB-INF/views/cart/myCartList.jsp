<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %> 

<c:set var="contextPath" value="${pageContext.request.contextPath}" />
<c:set var="myCartList" value="${cartMap.myCartList}" />
<c:set var="myGoodsList" value="${cartMap.myGoodsList}" />

<c:set var="totalGoodsNum" value="0" />
<c:set var="totalDeliveryPrice" value="0" />   
<c:set var="totalDiscountedPrice" value="0" /> 
<c:set var="totalGoodsPrice" value="0" />

<script type="text/javascript">
// 체크박스 선택/해제 시 하단 결제 정보창 실시간 연동 계산 함수
function calcGoodsPrice(bookPrice, obj) {
    const goodsQty = document.getElementById("cart_goods_qty"); // 기존 select_goods_qty id 불일치 수정
    
    const pTotalGoodsNum = document.getElementById("p_totalGoodsNum");
    const pTotalGoodsPrice = document.getElementById("p_totalGoodsPrice");
    const pFinalTotalPrice = document.getElementById("p_final_totalPrice");
    
    const hTotalGoodsNum = document.getElementById("h_totalGoodsNum");
    const hTotalGoodsPrice = document.getElementById("h_totalGoodsPrice");
    const hTotalDeliveryPrice = document.getElementById("h_totalDeliveryPrice");
    const hFinalTotalPrice = document.getElementById("h_final_totalPrice");
    
    let totalNum = Number(hTotalGoodsNum.value);
    let totalPrice = Number(hTotalGoodsPrice.value);
    let finalTotalPrice = 0;

    if (obj.checked === true) {
        totalNum += 1; // 체크 시 상품 종류 수 가산
        totalPrice += Number(goodsQty.value * bookPrice);
    } else {
        totalNum -= 1; // 체크 해제 시 감산
        totalPrice -= Number(goodsQty.value * bookPrice);
    }
    
    finalTotalPrice = totalPrice + Number(hTotalDeliveryPrice.value);
    
    // 히든 필드 값 업데이트
    hTotalGoodsNum.value = totalNum;
    hTotalGoodsPrice.value = totalPrice;
    hFinalTotalPrice.value = finalTotalPrice;
    
    // 화면 표시용 텍스트(HTML) 업데이트
    pTotalGoodsNum.innerHTML = totalNum + "개";
    pTotalGoodsPrice.innerHTML = totalPrice.toLocaleString() + "원";
    pFinalTotalPrice.innerHTML = finalTotalPrice.toLocaleString() + "원";
}

// 장바구니 수량 수정 (Ajax)
function modify_cart_qty(goods_id, index, cart_id) {
    // JSP에서 name="cart_goods_qty"를 추가한 input의 값을 가져옴
    const qty = document.getElementsByName("cart_goods_qty")[index].value;
    
    $.ajax({
        type: "post",
        url: "${contextPath}/cart/modifyCartQty", 
        data: {
            cart_id: cart_id, // 컨트롤러의 paramMap.get("cart_id")와 매핑
            qty: qty          // 컨트롤러의 paramMap.get("qty")와 매핑
        },
        success: function(data) {
            if (data.trim() === 'modify_success') {
                alert("수량을 변경했습니다!!");
                location.reload(); // 페이지 새로고침하여 계산값 갱신
            } else {
                alert("다시 시도해 주세요!!");
            }
        },
        error: function() {
            alert("에러가 발생했습니다.");
        }
    });
}

// 삭제 (Controller와 URL 매핑 일치)
function delete_cart_goods(cartId) {
    if (confirm("해당 상품을 삭제하시겠습니까?")) {
        const formObj = document.createElement("form");
        const iCart = document.createElement("input");
        iCart.name = "cart_id";
        iCart.value = cartId;
        iCart.type = "hidden";
        formObj.appendChild(iCart);
        document.body.appendChild(formObj);
        formObj.method = "post";
        formObj.action = "${contextPath}/cart/removeCartGoods";
        formObj.submit();
    }
}

// 단일 상품 주문하기
function fn_order_each_goods(goods_id, goods_title, goods_sales_price, fileName) {
    const cartGoodsQty = document.getElementById("cart_goods_qty").value;
    const formObj = document.createElement("form");
    
    const params = {
        "goods_id": goods_id,
        "goods_title": goods_title,
        "goods_sales_price": goods_sales_price,
        "goods_fileName": fileName,
        "orderGoodsQty": cartGoodsQty
    };

    for (let key in params) {
        let hiddenField = document.createElement("input");
        hiddenField.setAttribute("type", "hidden");
        hiddenField.setAttribute("name", key);
        hiddenField.setAttribute("value", params[key]);
        formObj.appendChild(hiddenField);
    }

    document.body.appendChild(formObj); 
    formObj.method = "post";
    formObj.action = "${contextPath}/order/order-each-goods";
    formObj.submit();
}

// 장바구니 선택 상품 전체 주문하기
function fn_order_all_cart_goods() {
    const objForm = document.frm_order_all_cart;
    const checkedGoods = objForm.checked_goods;
    const cartGoodsQty = objForm.cart_goods_qty;

    if (!checkedGoods) {
        alert("주문할 상품이 없습니다.");
        return;
    }

    let isChecked = false;
    // 체크박스가 여러 개인 경우
    if (checkedGoods.length) {
        for (let i = 0; i < checkedGoods.length; i++) {
            if (checkedGoods[i].checked) {
                isChecked = true;
                // 값을 "id:qty" 형태로 변환
                checkedGoods[i].value = checkedGoods[i].value + ":" + cartGoodsQty[i].value;
            }
        }
    } else {
        // 체크박스가 하나인 경우
        if (checkedGoods.checked) {
            isChecked = true;
            checkedGoods.value = checkedGoods.value + ":" + cartGoodsQty.value;
        }
    }

    if (!isChecked) {
        alert("주문할 상품을 최소 하나 이상 선택해주세요.");
        return;
    }

    objForm.method = "post";
    objForm.action = "${contextPath}/order/order-all-cart-goods";
    objForm.submit();
}
</script>

<form name="frm_order_all_cart">
    <table class="list_view">
        <tbody style="text-align: center;">
            <tr style="background: #33ff00;">
                <td class="fixed">구분</td>
                <td colspan="2" class="fixed">상품명</td>
                <td>정가</td>
                <td>판매가</td>
                <td>수량</td>
                <td>합계</td>
                <td>주문</td>
            </tr>
            
            <c:choose>
                <c:when test="${empty myCartList}">
                    <tr>
                        <td colspan="8" class="fixed"><strong>장바구니에 상품이 없습니다.</strong></td>
                    </tr>
                </c:when>
                <c:otherwise>
                    <c:forEach var="item" items="${myGoodsList}" varStatus="cnt">
                        <c:set var="cartDto" value="${myCartList[cnt.index]}" />
                        <tr>       
                            <td>
                                <input type="checkbox" name="checked_goods" checked value="${item.goods_id}">
                            </td>
                            <td class="goods_image">
                                <a href="${contextPath}/goods/detail?goods_id=${item.goods_id}">
                                    <img width="75" alt="${item.goods_title}" src="${contextPath}/thumbnails?goods_id=${item.goods_id}&fileName=${item.goods_fileName}" />
                                </a>
                            </td>
                            <td>
                                <h2><a href="${contextPath}/goods/detail?goods_id=${item.goods_id}">${item.goods_title}</a></h2>
                            </td>
                            <td class="price">
                                <span><fmt:formatNumber value="${item.goods_price}" type="number" />원</span>
                            </td>
                            <td>
                                <strong>
                                    <fmt:formatNumber value="${item.goods_sales_price * 0.9}" type="number" var="discountedPrice" />
                                    ${discountedPrice}원
                                </strong>
                            </td>
                            <td>
                                <input type="text" name="cart_goods_qty" id="cart_goods_qty_${cnt.index}" size="3" value="${cartDto.cart_goods_qty}"><br>
                                <a href="javascript:modify_cart_qty('${item.goods_id}', ${cnt.index}, '${cartDto.cart_id}');">
                                    <img width="25" alt="수량변경" src="${contextPath}/image/btn_modify_qty.jpg" style="margin-top: 5px;">
                                </a>
                            </td>
                            <td>
                                <strong>
                                    <fmt:formatNumber value="${item.goods_sales_price * 0.9 * cartDto.cart_goods_qty}" type="number" var="totalSalesPrice" />
                                    ${totalSalesPrice}원
                                </strong> 
                            </td>
                            <td>
                                <a href="javascript:fn_order_each_goods('${item.goods_id}', '${item.goods_title}', '${item.goods_sales_price}', '${item.goods_fileName}');">
                                    <img width="75" alt="주문하기" src="${contextPath}/image/btn_order.jpg">
                                </a><br>
                                <a href="javascript:delete_cart_goods('${cartDto.cart_id}');"> 
                                    <img width="75" alt="삭제" src="${contextPath}/image/btn_delete.jpg">
                                </a>
                            </td>
                        </tr>
                        <c:set var="totalGoodsPrice" value="${totalGoodsPrice + (item.goods_sales_price * 0.9 * cartDto.cart_goods_qty)}" />
                        <c:set var="totalGoodsNum" value="${totalGoodsNum + 1}" />
                    </c:forEach>
                </c:otherwise>
            </c:choose> 
        </tbody>
    </table>
</form>
        
    <div class="clear"></div>
    <br><br>
    
<table width="80%" class="list_view" style="background: #cacaff; margin-top: 20px;">
    <tbody>
        <tr style="text-align: center;" class="fixed">
            <td class="fixed">총 상품수</td>
            <td>총 상품금액</td>
            <td></td>
            <td>총 배송비</td>
            <td></td>
            <td>총 할인 금액</td>
            <td></td>
            <td>최종 결제금액</td>
        </tr>
        <tr style="text-align: center;">
            <td>
                <p id="p_totalGoodsNum">${totalGoodsNum}개</p>
                <input id="h_totalGoodsNum" type="hidden" value="${totalGoodsNum}" />
            </td>
            <td>
                <p id="p_totalGoodsPrice">
                    <fmt:formatNumber value="${totalGoodsPrice}" type="number" />원
                </p>
                <input id="h_totalGoodsPrice" type="hidden" value="${totalGoodsPrice}" />
            </td>
            <td><img width="25" src="${contextPath}/image/plus.jpg"></td>
            <td>
                <p id="p_totalDeliveryPrice">${totalDeliveryPrice}원</p>
                <input id="h_totalDeliveryPrice" type="hidden" value="${totalDeliveryPrice}" />
            </td>
            <td><img width="25" src="${contextPath}/image/minus.jpg"></td>
            <td> 
                <p id="p_totalSalesPrice">${totalDiscountedPrice}원</p>
                <input id="h_totalSalesPrice" type="hidden" value="${totalDiscountedPrice}" />
            </td>
            <td><img width="25" src="${contextPath}/image/equal.jpg"></td>
            <td>
                <p id="p_final_totalPrice">
                    <fmt:formatNumber value="${totalGoodsPrice + totalDeliveryPrice - totalDiscountedPrice}" type="number" />원
                </p>
                <input id="h_final_totalPrice" type="hidden" value="${totalGoodsPrice + totalDeliveryPrice - totalDiscountedPrice}" />
            </td>
        </tr>
    </tbody>
</table>

<div style="text-align: center; margin-top: 30px;">
    <a href="javascript:fn_order_all_cart_goods();">
        <img width="75" alt="최종 주문하기" src="${contextPath}/image/btn_order_final.jpg">
    </a>
    <a href="${contextPath}/main/main">
        <img width="75" alt="쇼핑 계속하기" src="${contextPath}/image/btn_shoping_continue.jpg">
    </a>
</div>