<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<div id="ad_main_banner">
    <ul class="bjqs">       
        <li><img width="775" height="145" alt="메인 배너 1" src="/image/main_banner01.jpg"></li>
        <li><img width="775" height="145" alt="메인 배너 2" src="/image/main_banner02.jpg"></li>
        <li><img width="775" height="145" alt="메인 배너 3" src="/image/main_banner03.jpg"></li> 
    </ul>
</div>

<div class="main_book">
    <c:set var="goodsCount" value="0" />
    <h3>베스트셀러</h3>
    <c:forEach var="item" items="${goodsMap.bestseller}">
        <c:set var="goodsCount" value="${goodsCount + 1}" />
        <div class="book">
            <a href="${contextPath}/goods/detail?goods_id=${item.goods_id}">
                <img class="link" alt="link-spacer" src="${contextPath}/image/1px.gif"> 
            </a> 
            <img width="121" height="154" alt="${item.goods_title}"
                 src="${contextPath}/thumbnails?goods_id=${item.goods_id}&fileName=${item.goods_fileName}">

            <div class="title">${item.goods_title}</div>
            <div class="price">
                <fmt:formatNumber value="${item.goods_price}" type="number" var="goods_price" />
                ${goods_price}원
            </div>
        </div>
        <c:if test="${goodsCount == 15}">
            <div class="book more_btn">
                <a href="${contextPath}/goods/list?status=bestseller">more</a>
            </div>
        </c:if>
    </c:forEach>
</div>

<div class="clear"></div>
<div id="ad_sub_banner">
    <img width="770" height="117" alt="서브 배너 1" src="/image/sub_banner01.jpg">
</div>

<div class="main_book">
    <c:set var="goodsCount" value="0" />
    <h3>새로 출판된 책</h3>
    <c:forEach var="item" items="${goodsMap.newbook}">
        <c:set var="goodsCount" value="${goodsCount + 1}" />
        <div class="book">
            <a href="${contextPath}/goods/detail?goods_id=${item.goods_id}">
                <img class="link" alt="link-spacer" src="${contextPath}/image/1px.gif"> 
            </a>
            <img width="121" height="154" alt="${item.goods_title}"
                 src="${contextPath}/thumbnails?goods_id=${item.goods_id}&fileName=${item.goods_fileName}">
            <div class="title">${item.goods_title}</div>
            <div class="price">
                <fmt:formatNumber value="${item.goods_price}" type="number" var="goods_price" />
                ${goods_price}원
            </div>
        </div>
        <c:if test="${goodsCount == 15}">
            <div class="book more_btn">
                <a href="${contextPath}/goods/list?status=newbook">more</a>
            </div>
        </c:if>
    </c:forEach>
</div>

<div class="clear"></div>
<div id="ad_sub_banner">
    <img width="770" height="117" alt="서브 배너 2" src="/image/sub_banner02.jpg">
</div>

<div class="main_book">
    <c:set var="goodsCount" value="0" />
    <h3>스테디셀러</h3>
    <c:forEach var="item" items="${goodsMap.steadyseller}">
        <c:set var="goodsCount" value="${goodsCount + 1}" />
        <div class="book">
            <a href="${contextPath}/goods/detail?goods_id=${item.goods_id}">
                <img class="link" alt="link-spacer" src="${contextPath}/image/1px.gif"> 
            </a>
            <img width="121" height="154" alt="${item.goods_title}"
                 src="${contextPath}/thumbnails?goods_id=${item.goods_id}&fileName=${item.goods_fileName}">
            <div class="title">${item.goods_title}</div>
            <div class="price">
                <fmt:formatNumber value="${item.goods_price}" type="number" var="goods_price" />
                ${goods_price}원
            </div>
        </div>
        <c:if test="${goodsCount == 15}">
            <div class="book more_btn">
                <a href="${contextPath}/goods/list?status=steadyseller">more</a>
            </div>
        </c:if>
    </c:forEach>
</div>