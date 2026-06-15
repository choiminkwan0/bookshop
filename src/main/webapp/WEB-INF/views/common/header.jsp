<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<script type="text/javascript">
    let loopSearch = true;

    function keywordSearch() {
        if (!loopSearch) return;

        const value = document.frmSearch.searchWord.value;
        if (!value.trim()) {
            hide('suggest');
            return;
        }

        $.ajax({
            type: "get",
            async: true,
            url: "${contextPath}/goods/keyword-search",
            data: { keyword: value },
            success: function (data) {
                const jsonInfo = (typeof data === "string") ? JSON.parse(data) : data;
                displayResult(jsonInfo);
            },
            error: function (xhr, status, error) {
                console.error("검색 중 에러 발생:", error);
            }
        });
    }

    function displayResult(jsonInfo) {
        if (jsonInfo && jsonInfo.keyword && jsonInfo.keyword.length > 0) {
            let html = '';

            for (let i = 0; i < jsonInfo.keyword.length; i++) {
                const word = jsonInfo.keyword[i];
                html += "<a href=\"javascript:select('" + word + "')\">" + word + "</a><br/>";
            }

            document.getElementById("suggestList").innerHTML = html;
            show('suggest');
        } else {
            hide('suggest');
        }
    }

    function select(selectedKeyword) {
        document.frmSearch.searchWord.value = selectedKeyword;
        loopSearch = false;
        hide('suggest');
    }

    function show(id) {
        const el = document.getElementById(id);
        if (el) el.style.display = 'block';
    }

    function hide(id) {
        const el = document.getElementById(id);
        if (el) el.style.display = 'none';
    }
</script>

<div id="logo">
    <a href="${contextPath}/main">
        <img width="176" height="80"
             src="${contextPath}/image/Booktopia_Logo.jpg"
             alt="booktopia">
    </a>
</div>

<div id="head_link">
    <ul>

        <c:choose>

            <c:when test="${isLogOn == true && !empty memberInfo}">
                <li><a href="${contextPath}/member/logout">로그아웃</a></li>
                <li><a href="${contextPath}/mypage/myPageMain">마이페이지</a></li>
                <li><a href="${contextPath}/cart/myCartList">장바구니</a></li>
                <li><a href="#">주문배송</a></li>
            </c:when>

            <c:otherwise>
                <li><a href="${contextPath}/member/loginForm">로그인</a></li>
                <li><a href="${contextPath}/member/memberForm">회원가입</a></li>
            </c:otherwise>

        </c:choose>

        <li><a href="#">고객센터</a></li>

        <c:if test="${isLogOn == true && memberInfo.member_id == 'admin'}">
            <li class="no_line">
                <a href="${contextPath}/admin/goods/adminGoodsMain">관리자</a>
            </li>
        </c:if>

    </ul>
</div>

<br>

<div id="search">
    <form name="frmSearch"
          action="${contextPath}/goods/search"
          method="get">

        <input name="searchWord"
               class="main_input"
               type="text"
               onkeyup="keywordSearch()"
               autocomplete="off">

        <input type="submit"
               class="btn1"
               value="검 색">

    </form>
</div>

<div id="suggest" style="display:none;">
    <div id="suggestList"></div>
</div>