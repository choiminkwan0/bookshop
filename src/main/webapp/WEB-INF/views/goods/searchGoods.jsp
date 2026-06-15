<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %> 
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<%
    // 엔터 개행 문자 및 br 태그 치환 변수 표준화
    pageContext.setAttribute("crcn", "\n");
    pageContext.setAttribute("br", "<br/>");
%> 

<hgroup>
    <h1>컴퓨터와 인터넷</h1>
    <h2>오늘의 책</h2>
</hgroup>

<section id="new_book">
    <h3>새로나온 책</h3>
    <div id="left_scroll">
        <a href="javascript:slide('left');">
            <img src="${contextPath}/image/left.gif" alt="이전">
        </a>
    </div>
    
    <div id="carousel_inner">
        <ul id="carousel_ul">
            <c:choose>
                <c:when test="${empty goodsList}">
                    <li>
                        <div id="book">
                            <a><h1>등록된 상품이 없습니다.</h1></a>
                        </div>
                    </li> 
                </c:when>
                <c:otherwise>
                    <c:forEach var="item" items="${goodsList}">
                        <li>
                            <div id="book">
                                <a href="${contextPath}/goods/detail?goods_id=${item.goods_id}">
                                    <img width="75" alt="${item.goods_title}" src="${contextPath}/thumbnails?goods_id=${item.goods_id}&fileName=${item.goods_fileName}">
                                </a>
                                <div class="sort">[컴퓨터 인터넷]</div>
                                <div class="title">
                                    <a href="${contextPath}/goods/detail?goods_id=${item.goods_id}">
                                        ${item.goods_title}
                                    </a>
                                </div>
                                <div class="writer">${item.goods_writer} | ${item.goods_publisher}</div>
                                <div class="price">
                                    <span>
                                        <fmt:formatNumber value="${item.goods_price}" type="number" var="goods_price" />
                                        ${goods_price}원
                                    </span> <br>
                                    <strong>
                                        <fmt:formatNumber value="${item.goods_price * 0.9}" type="number" var="discountedPrice" />
                                        ${discountedPrice}원
                                    </strong> (10% 할인)
                                </div>
                            </div>
                        </li>
                    </c:forEach> 
                </c:otherwise>
            </c:choose>
        </ul>
    </div>
    
    <div id="right_scroll">
        <a href="javascript:slide('right');">
            <img src="${contextPath}/image/right.gif" alt="다음">
        </a>
    </div>
    <input id="hidden_auto_slide_seconds" type="hidden" value="0">
    <div class="clear"></div>
</section>

<div class="clear"></div>

<div id="sorting">
    <ul>
        <li><a class="active" href="#">베스트 셀러</a></li>
        <li><a href="#">최신 출간</a></li>
        <li><a style="border: none;" href="#">최근 등록</a></li>
    </ul>
</div>

<table id="list_view">
    <tbody>
        <c:forEach var="item" items="${goodsList}"> 
            <tr>
                <td class="goods_image">
                    <a href="${contextPath}/goods/detail?goods_id=${item.goods_id}">
                        <img width="75" alt="${item.goods_title}" src="${contextPath}/thumbnails?goods_id=${item.goods_id}&fileName=${item.goods_fileName}">
                    </a>
                </td>
                <td class="goods_description">
                    <h2>
                        <a href="${contextPath}/goods/detail?goods_id=${item.goods_id}">${item.goods_title}</a>
                    </h2>
                    <c:set var="goodsPubDate" value="${item.goodsPublishedDate}" />
                    <c:set var="arr" value="${fn:split(goodsPubDate, ' ')}" />
                    <div class="writer_press">
                        ${item.goods_writer} 저 | ${item.goods_publisher} | <c:out value="${arr[0]}" />
                    </div>
                </td>
                <td class="price">
                    <span style="text-decoration: line-through; color: #888;">
                        <fmt:formatNumber value="${item.goods_price}" type="number" />원
                    </span><br>
                    <strong>
                        <fmt:formatNumber value="${item.goods_price * 0.9}" type="number" var="listDiscountedPrice" />
                        ${listDiscountedPrice}원
                    </strong><br>
                    <span style="color: red; font-size: 11px;">(10% 할인)</span>
                </td>
                <td><input type="checkbox" name="checkedGoods" value="${item.goods_id}"></td>
                <td class="buy_btns">
                    <ul>
                        <li><a href="${contextPath}/cart/add?goods_id=${item.goods_id}">장바구니</a></li>
                        <li><a href="#">구매하기</a></li>
                        <li><a href="#">비교하기</a></li>
                    </ul>
                </td>
            </tr>
        </c:forEach>
    </tbody>
</table>

<div class="clear"></div>

<%-- <jsp:include page="/WEB-INF/views/common/pagination.jsp" /> --%>
<div id="page_wrap">
    <ul id="page_control">
        <li><a class="no_border" href="#">Prev</a></li>
        <c:set var="pageNum" value="0" />
        <c:forEach var="count" begin="1" end="10" step="1">
            <c:choose>
                <c:when test="${count == 1}">
                    <li><a class="page_contrl_active" href="#">${count + pageNum * 10}</a></li>
                </c:when>
                <c:otherwise>
                    <c:choose>
                        <c:when test="${count == 1}">
                            <li><a class="page_contrl_active" href="#">${count + pageNum * 10}</a></li>
                        </c:when>
                        <c:otherwise>
                            <li><a href="#">${count + pageNum * 10}</a></li>
                        </c:otherwise>
                    </c:choose>
                </c:otherwise>
            </c:choose>
        </c:forEach>
        <li><a class="no_border" href="#">Next</a></li>
    </ul>
</div>