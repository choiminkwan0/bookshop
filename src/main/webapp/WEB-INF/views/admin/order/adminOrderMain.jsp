<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" isELIgnored="false" %>  
<%-- 💡 자카르타(Tomcat 10 이상) 규격에 맞춘 JSTL 코어 태그 선언 --%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<script type="text/javascript">
window.onload = function() {
    init();
}

// 화면이 표시되면서 각각의 주문건에 대한 배송 상태를 표시한다.
function init() {
    var frm_delivery_list = document.frm_delivery_list;
    if (!frm_delivery_list) return; // 폼이 없는 경우 방어 코드 추가

    var h_delivery_state = frm_delivery_list.h_delivery_state;
    var s_delivery_state = frm_delivery_list.s_delivery_state;
    
    // 요소가 없으면 함수 종료
    if (!h_delivery_state || !s_delivery_state) return; 

    if (h_delivery_state.length == undefined) {
        s_delivery_state.value = h_delivery_state.value; // 1건인 경우
    } else {
        // 조건식을 'i < s_delivery_state.length'로 수정
        for (var i = 0; i < s_delivery_state.length; i++) {
            s_delivery_state[i].value = h_delivery_state[i].value; // 여러 건인 경우
        }
    }
}

// 2. 관리자 주문 내역 기간별 조건 검색 (Service 날짜 처리와 연동)
function search_order_history(search_period){ 
    var temp = calcPeriod(search_period);
    var date = temp.split(",");
    var beginDate = date[0];
    var endDate = date[1];
    
    // 1. 이미 formObj가 있다면 삭제 (중복 방지)
    var existingForm = document.getElementById("searchForm");
    if (existingForm) {
        existingForm.parentNode.removeChild(existingForm);
    }
    
    var formObj = document.createElement("form");
    formObj.id = "searchForm"; // ID 부여
    
    // 2. input 생성 로직을 객체 배열로 단순화
    var inputs = {
        "beginDate": beginDate,
        "endDate": endDate
    };
    
    for (var key in inputs) {
        var input = document.createElement("input");
        input.type = "hidden";
        input.name = key;
        input.value = inputs[key];
        formObj.appendChild(input);
    }
    
    document.body.appendChild(formObj); 
    formObj.method = "get";
    formObj.action = "${contextPath}/admin/order/adminOrderMain.do";
    formObj.submit();
}

// 3. 날짜 연산 함수 (YYYY-MM-DD 생성)
function calcPeriod(search_period) {
    var dt = new Date();
    var endDate = new Date(); // 종료일은 오늘
    var beginDate = new Date(); // 시작일 계산용

    // 기간 계산
    if (search_period == 'today') {
        // 변화 없음
    } else if (search_period == 'one_week') {
        beginDate.setDate(dt.getDate() - 7);
    } else if (search_period == 'two_week') {
        beginDate.setDate(dt.getDate() - 14);
    } else if (search_period == 'one_month') {
        beginDate.setMonth(dt.getMonth() - 1);
    } else if (search_period == 'two_month') {
        beginDate.setMonth(dt.getMonth() - 2);
    } else if (search_period == 'three_month') {
        beginDate.setMonth(dt.getMonth() - 3);
    } else if (search_period == 'four_month') {
        beginDate.setMonth(dt.getMonth() - 4);
    }

    // 날짜 포맷팅 (YYYY-MM-DD)
    function formatDate(dateObj) {
        var y = dateObj.getFullYear();
        var m = ('0' + (dateObj.getMonth() + 1)).slice(-2);
        var d = ('0' + dateObj.getDate()).slice(-2);
        return y + '-' + m + '-' + d;
    }

    return formatDate(beginDate) + "," + formatDate(endDate);
}

// 4. 배송 상태 수정 AJAX
function fn_modify_order_state(order_id, select_id) {
    var s_delivery_state = document.getElementById(select_id);
    var value = s_delivery_state.value; // .selectedIndex를 거치지 않고 직접 가져올 수 있습니다.
      
    $.ajax({
        type: "post",
        url: "${contextPath}/admin/order/modifyDeliveryState.do",
        data: {
            "order_id": order_id,
            "delivery_state": value
        },
        // async: false 제거 (비동기 처리가 표준입니다)
        success: function(data) {
            var result = data.trim();
            if (result === 'mod_success') {
                alert("주문 정보를 수정했습니다.");
                location.href = "${contextPath}/admin/order/adminOrderMain.do"; // 슬래시 중복 수정
            } else if (result === 'failed') {
                alert("다시 시도해 주세요.");   
            }
        },
        error: function(xhr, status, error) {
            alert("에러가 발생했습니다: " + error);
        }
    });
}

// 5. 상세 검색 활성화/비활성화
function fn_enable_detail_search(r_search) {
    var frm = document.frm_delivery_list;
    var isDetail = (r_search.value === 'detail_search');
    
    // 비활성화/활성화할 요소들의 이름을 배열로 정의
    var targetFields = [
        "beginYear", "beginMonth", "beginDay", 
        "endYear", "endMonth", "endDay", 
        "s_search_type", "t_search_word", "btn_search"
    ];
    
    // 루프를 돌며 상태 일괄 적용
    targetFields.forEach(function(fieldName) {
        if (frm[fieldName]) {
            frm[fieldName].disabled = !isDetail;
        }
    });
}

// 6. 주문 상세 보기
function fn_detail_order(order_id) {
    // 1. 이미 존재하는 폼이 있다면 삭제 (중복 생성 방지)
    var existingForm = document.getElementById("orderDetailForm");
    if (existingForm) {
        existingForm.parentNode.removeChild(existingForm);
    }
    
    // 2. 폼 생성 및 ID 부여
    var formObj = document.createElement("form");
    formObj.id = "orderDetailForm"; 
    
    // 3. 주문번호 input 생성
    var i_order_id = document.createElement("input");
    i_order_id.type = "hidden"; // hidden 타입으로 명시
    i_order_id.name = "order_id";
    i_order_id.value = order_id;
    
    formObj.appendChild(i_order_id);
    document.body.appendChild(formObj); 
    
    // 4. 전송
    formObj.method = "post";
    formObj.action = "${contextPath}/admin/order/orderDetail.do";
    formObj.submit();
}

// 7. 상세 검색 수행
function fn_detail_search() {
    var frm = document.frm_delivery_list;
    
    // 1. 이미 존재하는 폼이 있다면 삭제 (중복 방지)
    var existingForm = document.getElementById("detailSearchForm");
    if (existingForm) {
        existingForm.parentNode.removeChild(existingForm);
    }

    // 2. 폼 생성 및 설정
    var formObj = document.createElement("form");
    formObj.id = "detailSearchForm";
    formObj.method = "post";
    formObj.action = "${contextPath}/admin/order/detailOrder.do";

    // 3. 입력 데이터 구성 (객체 배열화로 코드 간결화)
    var inputs = {
        "command": "list_detail_order_goods",
        "beginDate": frm.beginYear.value + "-" + frm.beginMonth.value + "-" + frm.beginDay.value,
        "endDate": frm.endYear.value + "-" + frm.endMonth.value + "-" + frm.endDay.value,
        "search_type": frm.s_search_type.value,
        "search_word": frm.t_search_word.value
    };

    // 4. Input 생성 및 폼에 추가
    for (var key in inputs) {
        var input = document.createElement("input");
        input.type = "hidden";
        input.name = key;
        input.value = inputs[key];
        formObj.appendChild(input);
    }

    // 5. 전송
    document.body.appendChild(formObj);
    formObj.submit();
}
</script>

<h3>주문 조회</h3>
<form name="frm_delivery_list" action="${contextPath}/admin/order/adminOrderMain.do" method="post">
    <table class="search_table" cellpadding="10" cellspacing="10">
        <tbody>
            <tr>
                <td>
                    <input type="radio" name="r_search_option" value="simple_search" checked onClick="fn_enable_detail_search(this)"/> 간단조회 &nbsp;&nbsp;&nbsp;
                    <input type="radio" name="r_search_option" value="detail_search" onClick="fn_enable_detail_search(this)" /> 상세조회
                </td>
            </tr>
            <tr>
                <td>
                    <%-- 날짜 선택 필드 --%>
                    <select name="curYear">
                        <c:forEach var="i" begin="0" end="5">
                            <c:set var="yearVal" value="${endYear - i}" />
                            <option value="${yearVal}" ${endYear == yearVal ? 'selected' : ''}>${yearVal}</option>
                        </c:forEach>
                    </select>년 
                    <select name="curMonth">
                        <c:forEach var="i" begin="1" end="12">
                            <option value="${i}" ${endMonth == i ? 'selected' : ''}>${i}</option>
                        </c:forEach>
                    </select>월
                    <select name="curDay">
                        <c:forEach var="i" begin="1" end="31">
                            <option value="${i}" ${endDay == i ? 'selected' : ''}>${i}</option>
                        </c:forEach>
                    </select>일 &nbsp;이전&nbsp;&nbsp;
                    
                    <%-- 버튼 영역 --%>
                    <a href="javascript:search_order_history('today')"><img src="${contextPath}/resources/image/btn_search_one_day.jpg"></a>
                    <a href="javascript:search_order_history('one_week')"><img src="${contextPath}/resources/image/btn_search_1_week.jpg"></a>
                    <a href="javascript:search_order_history('two_week')"><img src="${contextPath}/resources/image/btn_search_2_week.jpg"></a>
                    <a href="javascript:search_order_history('one_month')"><img src="${contextPath}/resources/image/btn_search_1_month.jpg"></a>
                    <a href="javascript:search_order_history('two_month')"><img src="${contextPath}/resources/image/btn_search_2_month.jpg"></a>
                    <a href="javascript:search_order_history('three_month')"><img src="${contextPath}/resources/image/btn_search_3_month.jpg"></a>
                    <a href="javascript:search_order_history('four_month')"><img src="${contextPath}/resources/image/btn_search_4_month.jpg"></a>
                    &nbsp;까지 조회
                </td>
            </tr>
            <%-- 상세 검색 필드 (처음에는 disabled 상태) --%>
<tr class="detail_search_row">
    <td>
        <%-- 검색 조건 --%>
        <select name="s_search_type" disabled>
            <option value="all" selected>전체</option>
            <option value="orderer_name">주문자이름</option>
            <option value="orderer_id">주문자아이디</option>
        </select>
        <input type="text" size="30" name="t_search_word" disabled />
        <input type="button" value="조회" name="btn_search" onClick="fn_detail_search()" disabled />
    </td>
</tr>

<%-- 상세 검색 기간 선택 (disabled 상태) --%>
<tr class="detail_search_row">
    <td>
        조회 기간: 
        <select name="beginYear" disabled>
            <c:forEach var="i" begin="0" end="5">
                <c:set var="val" value="${endYear - i}" />
                <option value="${val}" ${beginYear == val ? 'selected' : ''}>${val}</option>
            </c:forEach>
        </select>년 
        <select name="beginMonth" disabled>
            <c:forEach var="i" begin="1" end="12">
                <c:set var="val" value="${i < 10 ? '0' : ''}${i}" />
                <option value="${val}" ${beginMonth == i ? 'selected' : ''}>${val}</option>
            </c:forEach>
        </select>월
        <select name="beginDay" disabled>
            <c:forEach var="i" begin="1" end="31">
                <c:set var="val" value="${i < 10 ? '0' : ''}${i}" />
                <option value="${val}" ${beginDay == i ? 'selected' : ''}>${val}</option>
            </c:forEach>
        </select>일 &nbsp; ~ &nbsp;
        
        <select name="endYear" disabled>
            <c:forEach var="i" begin="0" end="5">
                <c:set var="val" value="${endYear - i}" />
                <option value="${val}" ${endYear == val ? 'selected' : ''}>${val}</option>
            </c:forEach>
        </select>년 
        <select name="endMonth" disabled>
            <c:forEach var="i" begin="1" end="12">
                <c:set var="val" value="${i < 10 ? '0' : ''}${i}" />
                <option value="${val}" ${endMonth == i ? 'selected' : ''}>${val}</option>
            </c:forEach>
        </select>월
        <select name="endDay" disabled>
            <c:forEach var="i" begin="1" end="31">
                <c:set var="val" value="${i < 10 ? '0' : ''}${i}" />
                <option value="${val}" ${endDay == i ? 'selected' : ''}>${val}</option>
            </c:forEach>
        </select>일
    </td>
</tr>

<%-- 조회된 기간 확인 (항상 출력) --%>
<tr>
    <td>
        조회된 기간: 
        <input type="text" size="4" value="${beginYear}" readonly />년
        <input type="text" size="4" value="${beginMonth}" readonly />월
        <input type="text" size="4" value="${beginDay}" readonly />일 ~
        <input type="text" size="4" value="${endYear}" readonly />년
        <input type="text" size="4" value="${endMonth}" readonly />월
        <input type="text" size="4" value="${endDay}" readonly />일
    </td>
</tr>
                <tr>
                    <td>
                        <select name="s_search_type" disabled>
                            <option value="all" selected>전체</option>
                            <option value="orderer_name">주문자이름</option>
                            <option value="orderer_id">주문자아이디</option>
                            <option value="orderer_hp">주문자휴대폰번호</option>
                            <option value="orderer_goods">주문상품품명</option>
                        </select>
                        <input type="text" size="30" name="t_search_word" disabled />  
                        <input type="button" value="조회" name="btn_search" onClick="fn_detail_search()" disabled />
                    </td>
                </tr>               
            </tbody>
        </table>
        <div class="clear"></div>
    </form>
    
    <div class="clear"></div>

<table class="list_view">
    <tbody align="center">
        <tr style="background:#33ff00">
            <td class="fixed">주문번호</td>
            <td class="fixed">주문일자</td>
            <td>주문내역</td>
            <td>배송상태</td>
            <td>배송수정</td>
        </tr>

        <c:choose>
            <c:when test="${empty newOrderList}">
                <tr><td colspan="5" class="fixed"><strong>주문한 상품이 없습니다.</strong></td></tr>
            </c:when>
            <c:otherwise>
                <c:forEach var="item" items="${newOrderList}" varStatus="i">
                    <c:if test="${item.order_id != pre_order_id}">
                        <%-- 상태별 색상 처리 --%>
                        <c:set var="rowColor" value="${item.delivery_state == 'delivery_prepared' ? 'lightgreen' : (item.delivery_state == 'finished_delivering' ? 'lightgray' : 'orange')}" />
                        
                        <tr bgcolor="${rowColor}">
                            <td width="10%"><a href="javascript:fn_detail_order('${item.order_id}')"><strong>${item.order_id}</strong></a></td>
                            <td width="20%"><strong>${item.pay_order_time}</strong></td>
                            <td width="50%" align="left">
                                <strong>주문자:${item.orderer_name} / ${item.orderer_hp}</strong><br>
                                <strong>수령자:${item.receiver_name} / ${item.receiver_hp1}-${item.receiver_hp2}-${item.receiver_hp3}</strong><br>
                                <strong>상품:${item.goods_title}(${item.order_goods_qty})</strong>
                            </td>
                            <td width="10%">
                                <select name="s_delivery_state${i.index}" id="s_delivery_state${i.index}">
                                    <c:forEach var="state" items="delivery_prepared,delivering,finished_delivering,cancel_order,returning_goods">
                                        <c:set var="stateLabel" value="${state == 'delivery_prepared' ? '배송준비중' : (state == 'delivering' ? '배송중' : (state == 'finished_delivering' ? '배송완료' : (state == 'cancel_order' ? '주문취소' : '반품')))}" />
                                        <option value="${state}" ${item.delivery_state == state ? 'selected' : ''}>${stateLabel}</option>
                                    </c:forEach>
                                </select>
                            </td>
                            <td width="10%">
                                <input type="button" value="배송수정" onClick="fn_modify_order_state('${item.order_id}','s_delivery_state${i.index}')"/>
                            </td>
                        </tr>
                    </c:if>
                    <c:set var="pre_order_id" value="${item.order_id}" />
                </c:forEach>
            </c:otherwise>
        </c:choose>

        <%-- 페이징 영역: 숫자 노출 오류 방지 --%>
        <tr>
            <td colspan="5" class="fixed">
                <c:forEach var="page" begin="1" end="10">
                    <c:if test="${section > 1 && page == 1}">
                        <a href="${contextPath}/admin/order/adminOrderMain.do?chapter=${section-1}&pageNum=${(section-1)*10 + 1}">[이전]</a>
                    </c:if>
                    <a href="${contextPath}/admin/order/adminOrderMain.do?chapter=${section}&pageNum=${page}">
                        ${(section-1)*10 + page}
                    </a>
                    <c:if test="${page == 10}">
                        <a href="${contextPath}/admin/order/adminOrderMain.do?chapter=${section+1}&pageNum=${section*10 + 1}">[다음]</a>
                    </c:if>
                </c:forEach>
            </td>
        </tr>
    </tbody>
</table>