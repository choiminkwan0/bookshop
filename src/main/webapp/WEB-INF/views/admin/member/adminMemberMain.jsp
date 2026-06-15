<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %> 
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<%-- 💡 액자 태그(html, head)는 완벽히 제거하고 곧바로 본문 스크립트 블록으로 진입 --%>
<script type="text/javascript">
function search_member(search_period) {
    var temp = calcPeriod(search_period);
    var date = temp.split(",");
    var beginDate = date[0].split("-");
    var endDate = date[1].split("-");
    
    var formObj = document.createElement("form");
    var params = {
        "beginYear": beginDate[0], 
        "beginMonth": parseInt(beginDate[1]),
        "beginDay": parseInt(beginDate[2]),
        "endYear": endDate[0], 
        "endMonth": parseInt(endDate[1]), 
        "endDay": parseInt(endDate[2])
    };
    
    for (var key in params) {
        var input = document.createElement("input");
        input.type = "hidden";
        input.name = key;
        input.value = params[key];
        formObj.appendChild(input);
    }
    
    document.body.appendChild(formObj);
    formObj.method = "get";
    formObj.action = "/admin/member/adminMemberMain"; 
    formObj.submit();
}

function calcPeriod(search_period) {
    var now = new Date();
    var endDateObj = new Date(); // 종료일 (오늘)
    var beginDateObj = new Date(); // 시작일 (계산될 날짜)

    // 기간 설정
    if (search_period === 'today') {
        // 변화 없음
    } else if (search_period === 'one_week') {
        beginDateObj.setDate(now.getDate() - 7);
    } else if (search_period === 'two_week') {
        beginDateObj.setDate(now.getDate() - 14);
    } else if (search_period === 'one_month') {
        beginDateObj.setMonth(now.getMonth() - 1);
    } else if (search_period === 'two_month') {
        beginDateObj.setMonth(now.getMonth() - 2);
    } else if (search_period === 'three_month') {
        beginDateObj.setMonth(now.getMonth() - 3);
    } else if (search_period === 'four_month') {
        beginDateObj.setMonth(now.getMonth() - 4);
    }

    // 날짜 포맷팅 함수 (내부 유틸리티)
    function formatDate(date) {
        var y = date.getFullYear();
        var m = ('0' + (date.getMonth() + 1)).slice(-2);
        var d = ('0' + date.getDate()).slice(-2);
        return y + '-' + m + '-' + d;
    }

    return formatDate(beginDateObj) + "," + formatDate(endDateObj);
}

function fn_member_detail(member_id) {
    // 1. 폼 객체 동적 생성
    var formObj = document.createElement("form");
    
    // 2. 전달할 데이터 설정
    var i_member_id = document.createElement("input");
    i_member_id.type = "hidden"; // hidden 타입으로 명시
    i_member_id.name = "member_id";
    i_member_id.value = member_id;
    
    // 3. 폼에 input 추가 및 body에 부착
    formObj.appendChild(i_member_id);
    document.body.appendChild(formObj);
    
    // 4. 전송 설정 (기존에는 POST를 쓰셨지만, 상세 조회는 보통 GET이 적합합니다)
    formObj.method = "post"; 
    formObj.action = "/admin/member/memberDetail"; 
    
    // 5. 전송
    formObj.submit();
}

function fn_enable_detail_search(r_search) {
    var frm = document.frm_delivery_list;
    var isDetail = (r_search.value === 'detail_search');

    var fields = [
        "beginYear", "beginMonth", "beginDay", 
        "endYear", "endMonth", "endDay", 
        "s_search_type", "t_search_word"
    ];

    for (var i = 0; i < fields.length; i++) {
        var field = frm.elements[fields[i]];
        if (field) {
            // disabled 대신 readonly를 사용하여 값은 전송되도록 변경
            field.readOnly = !isDetail;
            field.disabled = !isDetail; 
        }
    }
}
function fn_detail_search() {
    var frm = document.frm_delivery_list;
    
    // 1. 폼 생성
    var formObj = document.createElement("form");
    formObj.method = "post";
    formObj.action = "/admin/member/adminMemberMain";

    // 2. 서버가 받는 파라미터와 정확히 매칭 (이름 틀리면 안 됩니다!)
    var params = {
        "beginYear": frm.beginYear.value,
        "beginMonth": frm.beginMonth.value,
        "beginDay": frm.beginDay.value,
        "endYear": frm.endYear.value,
        "endMonth": frm.endMonth.value,
        "endDay": frm.endDay.value
    };

    // 3. 폼에 input 추가
    for (var key in params) {
        var input = document.createElement("input");
        input.type = "hidden";
        input.name = key;
        input.value = params[key];
        formObj.appendChild(input);
    }

    document.body.appendChild(formObj);
    
    // [중요] 디버깅용: 전송 직전 값을 콘솔로 확인
    console.log("서버로 보내는 파라미터:", params);
    
    formObj.submit();
}
</script>
<h3>회원 조회</h3>
<form name="frm_delivery_list" action="${contextPath}/admin/member/adminMemberMain" method="post">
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
                    <a href="javascript:search_member('today')"><img src="${contextPath}/resources/image/btn_search_one_day.jpg"></a>
                    <a href="javascript:search_member('one_week')"><img src="${contextPath}/resources/image/btn_search_1_week.jpg"></a>
                    <a href="javascript:search_member('two_week')"><img src="${contextPath}/resources/image/btn_search_2_week.jpg"></a>
                    <a href="javascript:search_member('one_month')"><img src="${contextPath}/resources/image/btn_search_1_month.jpg"></a>
                    <a href="javascript:search_member('two_month')"><img src="${contextPath}/resources/image/btn_search_2_month.jpg"></a>
                    <a href="javascript:search_member('three_month')"><img src="${contextPath}/resources/image/btn_search_3_month.jpg"></a>
                    <a href="javascript:search_member('four_month')"><img src="${contextPath}/resources/image/btn_search_4_month.jpg"></a>
                    &nbsp;까지 조회
                </td>
            </tr>
            <tr class="detail_search_row">
                <td>
                    <select name="s_search_type" disabled>
                        <option value="member_id">아이디</option>
                        <option value="member_name">이름</option>
                        <option value="member_hp_num">휴대폰번호</option>
                    </select>
                    <input type="text" size="30" name="t_search_word" disabled />
                    <input type="button" value="조회" name="btn_search" onClick="fn_detail_search()" disabled />
                </td>
            </tr>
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
        </tbody>
    </table>
<table>
        <tr>
            <td>
                조회 기간:
                <%-- 💡 beginYear 세팅 --%>
                <select name="beginYear" disabled>
                    <c:forEach var="i" begin="0" end="5">
                        <c:set var="bYear" value="${not empty beginYear ? beginYear : 2026}" />
                        <c:choose>
                            <c:when test="${i == 0}">
                                <option value="${bYear}" selected>${bYear}</option>
                            </c:when>
                            <c:otherwise>
                                <option value="${bYear - i}">${bYear - i}</option>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>
                </select>년 
                
                <%-- 💡 beginMonth 세팅 --%>
                <select name="beginMonth" disabled>
                    <c:forEach var="i" begin="1" end="12">
                        <c:set var="formattedMonth" value="${i < 10 ? '0' : ''}${i}" />
                        <c:choose>
                            <c:when test="${(not empty beginMonth ? beginMonth : 1) == i}">
                                <option value="${formattedMonth}" selected>${formattedMonth}</option>
                            </c:when>
                            <c:otherwise>
                                <option value="${formattedMonth}">${formattedMonth}</option>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>                        
                </select>월
                
                <%-- 💡 beginDay 세팅 --%>
                <select name="beginDay" disabled>
                    <c:forEach var="i" begin="1" end="31">
                        <c:set var="formattedDay" value="${i < 10 ? '0' : ''}${i}" />
                        <c:choose>
                            <c:when test="${(not empty beginDay ? beginDay : 1) == i}">
                                <option value="${formattedDay}" selected>${formattedDay}</option>
                            </c:when>
                            <c:otherwise>
                                <option value="${formattedDay}">${formattedDay}</option>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>   
                </select>일 &nbsp; ~
                
                <%-- 💡 endYear 세팅 --%>
                <select name="endYear" disabled>
                    <c:forEach var="i" begin="0" end="5">
                        <c:set var="eYear" value="${not empty endYear ? endYear : 2026}" />
                        <c:choose>
                            <c:when test="${i == 0}">
                                <option value="${eYear}" selected>${eYear}</option>
                            </c:when>
                            <c:otherwise>
                                <option value="${eYear - i}">${eYear - i}</option>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>
                </select>년 
                
                <%-- 💡 endMonth 세팅 --%>
                <select name="endMonth" disabled>
                    <c:forEach var="i" begin="1" end="12">
                        <c:set var="formattedMonth" value="${i < 10 ? '0' : ''}${i}" />
                        <c:choose>
                            <c:when test="${(not empty endMonth ? endMonth : 6) == i}">
                                <option value="${formattedMonth}" selected>${formattedMonth}</option>
                            </c:when>
                            <c:otherwise>
                                <option value="${formattedMonth}">${formattedMonth}</option>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>                        
                </select>월
                
                <%-- 💡 endDay 세팅 --%>
                <select name="endDay" disabled>
                    <c:forEach var="i" begin="1" end="31">
                        <c:set var="formattedDay" value="${i < 10 ? '0' : ''}${i}" />
                        <c:choose>
                            <c:when test="${(not empty endDay ? endDay : 9) == i}">
                                <option value="${formattedDay}" selected>${formattedDay}</option>
                            </c:when>
                            <c:otherwise>
                                <option value="${formattedDay}">${formattedDay}</option>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>   
                </select>일
            </td>
        </tr>
    </table>
<div class="clear"></div>

<table class="list_view">
    <tbody align="center">
        <tr align="center" bgcolor="#ffcc00">
            <td class="fixed">회원아이디</td>
            <td class="fixed">회원이름</td>
            <td>휴대폰번호</td>
            <td>주소</td>
            <td>가입일</td>
            <td>탈퇴여부</td>
        </tr>

        <c:choose>
            <c:when test="${empty memberList}">
                <tr>
                    <td colspan="6" class="fixed">
                        <strong>조회된 회원이 없습니다.</strong>
                    </td>
                </tr>
            </c:when>
            <c:otherwise>
                <c:forEach var="item" items="${memberList}">
                    <tr>
                        <td width="10%">
                            <a href="${contextPath}/admin/member/memberDetail?member_id=${item.member_id}">
                                <strong>${item.member_id}</strong>
                            </a>
                        </td>
                        <td width="10%"><strong>${item.member_name}</strong></td>
                        <td width="10%"><strong>${item.hp1}-${item.hp2}-${item.hp3}</strong></td>
                        <td width="40%">
                            ${item.roadAddress}<br>${item.jibunAddress}<br>${item.namujiAddress}
                        </td>
                        <td width="10%"><strong>${fn:substring(item.joinDate, 0, 10)}</strong></td>
                        <td width="10%">
                            <strong>${item.del_yn == 'N' ? '활동중' : '탈퇴'}</strong>
                        </td>
                    </tr>
                </c:forEach>
            </c:otherwise>
        </c:choose>

        <%-- 페이징 영역: c:choose 바깥으로 배치하여 항상 보이도록 설정 --%>
        <tr>
            <td colspan="6" class="fixed">
                <c:forEach var="page" begin="1" end="10">
                    <c:if test="${section > 1 && page == 1}">
                        <a href="${contextPath}/admin/member/adminMemberMain?chapter=${section-1}&pageNum=${(section-1)*10 + 1}">[이전]</a>
                    </c:if>
                    
                    <a href="${contextPath}/admin/member/adminMemberMain?chapter=${section}&pageNum=${page}">
                        ${(section-1)*10 + page}
                    </a>
                    
                    <c:if test="${page == 10}">
                        <a href="${contextPath}/admin/member/adminMemberMain?chapter=${section+1}&pageNum=${section*10 + 1}">[다음]</a>
                    </c:if>
                </c:forEach>
            </td>
        </tr>
    </tbody>
</table>
</form>