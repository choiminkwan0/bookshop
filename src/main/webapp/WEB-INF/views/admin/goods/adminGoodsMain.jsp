<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<script>
    function search_goods_list(fixedSearchPeriod){
        var formObj = document.createElement("form");
        var i_fixedSearch_period = document.createElement("input");
        
        i_fixedSearch_period.name = "fixedSearchPeriod";
        i_fixedSearch_period.value = fixedSearchPeriod;
        
        formObj.appendChild(i_fixedSearch_period);
        document.body.appendChild(formObj); 
        formObj.method = "get";
        formObj.action = "${contextPath}/admin/goods/adminGoodsMain";
        formObj.submit();
    }
</script>

<h3>상품 조회</h3>
<form method="post">   
    <table cellpadding="10" cellspacing="10">
        <tbody>
            <tr>
                <td>
                    <input type="radio" name="r_search" checked /> 등록일로조회 &nbsp;&nbsp;&nbsp;
                    <input type="radio" name="r_search" /> 상세조회 &nbsp;&nbsp;&nbsp;
                </td>
            </tr>
            <tr>
                <td>
                    <select name="curYear">
                        <c:forEach var="i" begin="0" end="5">
                            <option value="${endYear - i}" ${endYear == (endYear - i) ? 'selected' : ''}>${endYear - i}</option>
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
                    </select>일 &nbsp;이전&nbsp;&nbsp;&nbsp;&nbsp; 
                    
                    <a href="javascript:search_goods_list('today')"><img src="${contextPath}/resources/image/btn_search_one_day.jpg" alt="당일조회"></a>
                    <a href="javascript:search_goods_list('one_week')"><img src="${contextPath}/resources/image/btn_search_1_week.jpg" alt="1주조회"></a>
                    <a href="javascript:search_goods_list('two_week')"><img src="${contextPath}/resources/image/btn_search_2_week.jpg" alt="2주조회"></a>
                    <a href="javascript:search_goods_list('one_month')"><img src="${contextPath}/resources/image/btn_search_1_month.jpg" alt="1개월조회"></a>
                    <a href="javascript:search_goods_list('two_month')"><img src="${contextPath}/resources/image/btn_search_2_month.jpg" alt="2개월조회"></a>
                    <a href="javascript:search_goods_list('three_month')"><img src="${contextPath}/resources/image/btn_search_3_month.jpg" alt="3개월조회"></a>
                    <a href="javascript:search_goods_list('four_month')"><img src="${contextPath}/resources/image/btn_search_4_month.jpg" alt="4개월조회"></a>
                    &nbsp;까지 조회
                </td>
            </tr>
            <tr>
                <td>
                    <select name="search_condition" disabled>
                        <option value="전체" selected>전체</option>
                        <option value="제품번호">상품번호</option>
                        <option value="제품이름">상품이름</option>
                        <option value="제조사">제조사</option>
                    </select>
                    <input type="text" size="30" disabled />  
                    <input type="button" value="조회" disabled />
                </td>
            </tr>
            <tr>
                <td>
                    조회한 기간:
                    <input type="text" size="4" value="${beginYear}" />년
                    <input type="text" size="4" value="${beginMonth}" />월  
                    <input type="text" size="4" value="${beginDay}" />일   
                    &nbsp; ~ &nbsp;
                    <input type="text" size="4" value="${endYear}" />년 
                    <input type="text" size="4" value="${endMonth}" />월  
                    <input type="text" size="4" value="${endDay}" />일                                         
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
            <td>상품번호</td>
            <td>상품이름</td>
            <td>저자</td>
            <td>출판사</td>
            <td>상품가격</td>
            <td>입고일자</td>
            <td>출판일</td>
        </tr>
        <c:choose>
            <c:when test="${empty goodsList}">        
                <tr>
                    <td colspan="7" class="fixed">
                        <strong>조회된 상품이 없습니다.</strong>
                    </td>
                </tr>
            </c:when>
            <c:otherwise>
                <c:forEach var="item" items="${goodsList}">
                    <tr>    
                        <td><strong>${item.goods_id}</strong></td>
                        <td>
                            <a href="${contextPath}/admin/goods/modifyGoodsForm?goods_id=${item.goods_id}">
                                <strong>${item.goods_title}</strong>
                            </a> 
                        </td>
                        <td><strong>${item.goods_writer}</strong></td>
                        <td><strong>${item.goods_publisher}</strong></td>
                        <td><strong>${item.goods_sales_price}</strong></td>
                        <td><strong>${item.goods_credate}</strong></td>
                        <td>
                            <c:set var="pub_date" value="${item.goods_published_date}" />
                            <c:set var="arr" value="${fn:split(pub_date, ' ')}" />
                            <strong><c:out value="${arr[0]}" /></strong>
                        </td>
                    </tr>
                </c:forEach>
            </c:otherwise>
        </c:choose>
        
        <%-- 하단 페이징 처리 --%>
        <tr>
            <td colspan="7" class="fixed">
                <c:forEach var="page" begin="1" end="10" step="1">
                    <c:if test="${section > 1 && page == 1}">
                        <a href="${contextPath}/admin/goods/adminGoodsMain?section=${section-1}&pageNum=${(section-1)*10 + 1}">&nbsp;&nbsp;Before </a>
                    </c:if>
                    <a href="${contextPath}/admin/goods/adminGoodsMain?section=${section}&pageNum=${page}">${(section-1)*10 + page} </a>
                    <c:if test="${page == 10}">
                        <a href="${contextPath}/admin/goods/adminGoodsMain?section=${section+1}&pageNum=${section*10+1}">&nbsp;Next</a>
                    </c:if> 
                </c:forEach> 
            </td>
        </tr>
    </tbody>
</table>

<div class="clear"></div>
<br><br><br>

<h3>상품등록하기</h3>
<div id="search">
    <form action="${contextPath}/admin/goods/addNewGoodsForm" method="get">
        <input type="submit" value="상품 등록하기">
    </form>
</div>