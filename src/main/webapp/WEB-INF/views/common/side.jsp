<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<nav>
    <ul>
        <c:choose>
            <%-- 1. 관리자 모드 사이드 메뉴 --%>
            <c:when test="${sideMenu == 'adminMode'}">
                <li>
                    <h3>주요기능</h3>
                    <ul>
                        <li><a href="${contextPath}/admin/goods/adminGoodsMain">상품관리</a></li>
                        <li><a href="${contextPath}/admin/order/adminOrderMain">주문관리</a></li>
                        <li><a href="${contextPath}/admin/member/adminMemberMain">회원관리</a></li>
                        <li><a href="#">배송관리</a></li>
                        <li><a href="#">게시판관리</a></li>
                    </ul>
                </li>
            </c:when>

            <%-- 2. 마이페이지 모드 사이드 메뉴 --%>
            <c:when test="${sideMenu == 'myPage'}">
                <li>
                    <h3>주문내역</h3>
                    <ul>
                        <li><a href="${contextPath}/mypage/listMyOrderHistory">주문내역/배송 조회</a></li>
                        <li><a href="#">반품/교환 신청 및 조회</a></li>
                        <li><a href="#">취소 주문 내역</a></li>
                        <li><a href="#">세금 계산서</a></li>
                    </ul>
                </li>
                <li>
                    <h3>정보내역</h3>
                    <ul>
                        <li><a href="${contextPath}/mypage/myDetailInfo">회원정보관리</a></li>
                        <li><a href="#">나의 주소록</a></li>
                        <li><a href="#">개인정보 동의내역</a></li>
                        <li><a href="#">회원탈퇴</a></li>
                    </ul>
                </li>
            </c:when>

            <%-- 3. 일반 사용자 모드 (기본 도서/음반 카테고리) --%>
            <c:otherwise>
                <li>
                    <h3 style="padding-left: 20px;">국내외 도서</h3>
                    <ul>
                        <li><a href="${contextPath}/goods/list?sort=컴퓨터와 인터넷">IT/인터넷</a></li>
                        <li><a href="#">경제/경영</a></li>
                        <li><a href="#">대학교재</a></li>
                        <li><a href="#">자기계발</a></li>
                        <li><a href="#">자연과학/공학</a></li>
                        <li><a href="#">역사/인문학</a></li>
                    </ul>
                </li>
                <li>
                    <h3 style="padding-left: 20px;">음반</h3>
                    <ul>
                        <li><a href="#">가요</a></li>
                        <li><a href="#">록</a></li>
                        <li><a href="#">클래식</a></li>
                        <li><a href="#">뉴에이지</a></li>
                        <li><a href="#">재즈</a></li>
                        <li><a href="#">기타</a></li>
                    </ul>
                </li>
             </c:otherwise>
        </c:choose> 
    </ul>
</nav>

<div class="clear"></div>

<div class="side_banner">
    <a href="#"><img width="190" height="163" alt="네이버페이" src="${contextPath}/image/n-pay.jpg"></a>
</div>

<div id="notice">
    <h2>공지사항</h2>
    <ul>
        <c:forEach var="i" begin="1" end="5" step="1">
            <li><a href="#">공지사항입니다. ${i}</a></li>
        </c:forEach>
    </ul>
</div>

<div class="side_banner">
    <a href="#"><img width="190" height="362" alt="사이드 배너" src="${contextPath}/image/side_banner1.jpg"></a>
</div>
<div class="side_banner">
    <a href="#"><img width="190" height="104" alt="고객센터" src="${contextPath}/image/call_center_logo.jpg"></a>
</div>
<div class="side_banner">
    <a href="#"><img width="190" height="69" alt="Q&A" src="${contextPath}/image/QnA_logo.jpg"></a>
</div>