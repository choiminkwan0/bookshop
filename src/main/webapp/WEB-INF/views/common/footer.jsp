<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<footer>
    <ul class="footer-links">
        <li><a href="#">회사소개</a></li>
        <li><a href="#">이용약관</a></li>
        <li><a href="#">개인정보취급방침</a></li>
        <li><a href="#">제휴/도서홍보</a></li>
        <li><a href="#">광고센터</a></li>
        <li><a href="#">고객만족센터</a></li>
        <li class="no_line"><a href="#">찾아오시는길</a></li>
    </ul>

    <div class="clear"></div>

    <div class="footer-info">
        <a href="${contextPath}/main">
            <img width="147" height="62" alt="Booktopia" src="<c:url value='/resources/image/Booktopia_Logo2.jpg'/>" />
        </a>
        
        <div class="company-details" style="padding-left:200px">
            ㈜북토피아 | 대표이사: 이병승 | 주소: 서울시 종로구 종로3 (우: 03133) <br>
            사업자등록번호: 102-81-11111 | 통신판매업신고번호: 제 666호 
            <a href="#">▶사업자정보확인</a><br>
            개인정보보호책임자: 김길동 (<a href="mailto:privacy@google.co.kr">privacy@google.co.kr</a>) <br>
            대표전화: 1544-1544 | 팩스: 0502-977-7777 <br>
            COPYRIGHT(C) 북토피아 BOOK CENTRE ALL RIGHTS RESERVED.
        </div>
    </div>
</footer>