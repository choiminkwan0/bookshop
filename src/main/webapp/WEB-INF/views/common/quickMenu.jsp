<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<script type="text/javascript">
    let arrayIndex = 0;
    // .do 제거 및 RESTful style 경로 변경
    const SERVER_URL = "${contextPath}/thumbnails"; 

    function fn_show_next_goods() {
        const imgSticky = document.getElementById("img_sticky");
        const curGoodsNum = document.getElementById("cur_goods_num");
        const hGoodsId = document.frm_sticky.h_goods_id;
        const hGoodsFileName = document.frm_sticky.h_goods_fileName;
        
        // 최근 본 상품이 1개뿐일 경우 배열이 아니므로 예외 처리 필요
        if (!hGoodsId) return;
        const totalLength = hGoodsId.length ? hGoodsId.length : 1;

        if (arrayIndex < totalLength - 1) {
            arrayIndex++;
        }
            
        const goods_id = hGoodsId.length ? hGoodsId[arrayIndex].value : hGoodsId.value;
        const fileName = hGoodsFileName.length ? hGoodsFileName[arrayIndex].value : hGoodsFileName.value;
        
        imgSticky.src = SERVER_URL + "?goods_id=" + goods_id + "&fileName=" + fileName;
        curGoodsNum.innerHTML = arrayIndex + 1;
    }

    function fn_show_previous_goods() {
        const imgSticky = document.getElementById("img_sticky");
        const curGoodsNum = document.getElementById("cur_goods_num");
        const hGoodsId = document.frm_sticky.h_goods_id;
        const hGoodsFileName = document.frm_sticky.h_goods_fileName;
        
        if (!hGoodsId) return;

        if (arrayIndex > 0) {
            arrayIndex--;
        }
        
        const goods_id = hGoodsId.length ? hGoodsId[arrayIndex].value : hGoodsId.value;
        const fileName = hGoodsFileName.length ? hGoodsFileName[arrayIndex].value : hGoodsFileName.value;
        
        imgSticky.src = SERVER_URL + "?goods_id=" + goods_id + "&fileName=" + fileName;
        curGoodsNum.innerHTML = arrayIndex + 1;
    }

    function goodsDetail() {
        const curGoodsNum = document.getElementById("cur_goods_num");
        const arrIdx = parseInt(curGoodsNum.innerHTML) - 1;
        
        const hGoodsId = document.frm_sticky.h_goods_id;
        if (!hGoodsId) return;
        
        // 상품이 여러 개일 때와 단일 개수일 때의 분기 처리
        const goods_id = hGoodsId.length ? hGoodsId[arrIdx].value : hGoodsId.value;
        
        const formObj = document.createElement("form");
        const iGoodsId = document.createElement("input"); 
        
        iGoodsId.name = "goods_id";
        iGoodsId.value = goods_id;
        
        formObj.appendChild(iGoodsId);
        document.body.appendChild(formObj); 
        formObj.method = "get";
        // .do 확장자 제거 및 CamelCase 적용
        formObj.action = "${contextPath}/goods/detail"; 
        formObj.submit();
    }
</script>  
 
<div id="sticky">
    <ul>
        <li>
            <a href="#">
                <img width="24" height="24" alt="facebook" src="${contextPath}/image/facebook_icon.png"> 페이스북
            </a>
        </li>
        <li>
            <a href="#">
                <img width="24" height="24" alt="twitter" src="${contextPath}/image/twitter_icon.png"> 트위터
            </a>
        </li>
        <li>
            <a href="#">
                <img width="24" height="24" alt="rss" src="${contextPath}/image/rss_icon.png"> RSS 피드
            </a>
        </li>
    </ul>
    
    <div class="recent">
        <h3>최근 본 상품</h3>
        <form name="frm_sticky">           
            <ul>
                <c:choose>
                    <c:when test="${empty quickGoodsList}">
                        <strong>상품이 없습니다.</strong>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="item" items="${quickGoodsList}" varStatus="itemNum">
                            <c:choose>
                                <c:when test="${itemNum.count == 1}">
                                    <a href="javascript:goodsDetail();">
                                        <img width="75" height="95" id="img_sticky"  
                                             src="${contextPath}/thumbnails?goods_id=${item.goods_id}&fileName=${item.goods_fileName}">
                                    </a>
                                    <input type="hidden" name="h_goods_id" value="${item.goods_id}" />
                                    <input type="hidden" name="h_goods_fileName" value="${item.goods_fileName}" />
                                    <br>
                                </c:when>
                                <c:otherwise>
                                    <input type="hidden" name="h_goods_id" value="${item.goods_id}" />
                                    <input type="hidden" name="h_goods_fileName" value="${item.goods_fileName}" />
                                </c:otherwise>
                            </c:choose>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </ul>
        </form>         
    </div>
    
    <div>
        <c:choose>
            <c:when test="${empty quickGoodsList}">
                <h5>&nbsp;&nbsp;&nbsp;&nbsp;0/0&nbsp;</h5>
            </c:when>
            <c:otherwise>
                <h5>
                    <a href="javascript:fn_show_previous_goods();">이전</a>&nbsp;
                    <span id="cur_goods_num">1</span>/${quickGoodsListNum}&nbsp;
                    <a href="javascript:fn_show_next_goods();">다음</a>
                </h5>
            </c:otherwise>
        </c:choose>
    </div>
</div>