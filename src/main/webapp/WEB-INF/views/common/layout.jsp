<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${not empty pageTitle ? pageTitle : '북토피아'}</title>
    
    <link href="${contextPath}/css/main.css" rel="stylesheet" type="text/css" media="screen">
    <link href="${contextPath}/css/basic-jquery-slider.css" rel="stylesheet" type="text/css" media="screen">
    <link href="${contextPath}/css/mobile.css" rel="stylesheet" type="text/css">

    <script src="${contextPath}/jquery/jquery-1.6.2.min.js" type="text/javascript"></script>
    <script src="${contextPath}/jquery/jquery.easing.1.3.js" type="text/javascript"></script>
    <script src="${contextPath}/jquery/stickysidebar.jquery.js" type="text/javascript"></script>
    <script src="${contextPath}/jquery/basic-jquery-slider.js" type="text/javascript"></script>
    <script src="${contextPath}/jquery/tabs.js" type="text/javascript"></script>
    <script src="${contextPath}/jquery/carousel.js" type="text/javascript"></script>
    
    <script type="text/javascript">
        $(document).ready(function() {
            $('#ad_main_banner').bjqs({
                'width' : 775,
                'height' : 145,
                'showMarkers' : true,
                'showControls' : false,
                'centerMarkers' : false
            });
            
            $("#sticky").stickySidebar({
                timer : 100,
                easing : "easeInBounce"
            });
        });
    </script>
</head>
<body>
    <div id="outer_wrap">
        <div id="wrap">
            <header>
                <jsp:include page="/WEB-INF/views/common/header.jsp" />
            </header>
            
            <div class="clear"></div>
            
            <aside>
                <jsp:include page="/WEB-INF/views/common/side.jsp" />
            </aside>
            
            <article>
                <%-- 인터셉터가 전달한 ${bodyView} 경로를 통해 본문 JSP를 강제로 로드 --%>
                <jsp:include page="/WEB-INF/views/${bodyView}.jsp" />
            </article>
            
            <div class="clear"></div>
            
            <footer>
                <jsp:include page="/WEB-INF/views/common/footer.jsp" />
            </footer>
        </div>
        <jsp:include page="/WEB-INF/views/common/quickMenu.jsp" />
    </div>
</body>
</html>