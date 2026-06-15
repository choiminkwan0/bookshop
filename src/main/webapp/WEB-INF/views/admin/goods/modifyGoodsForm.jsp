<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="contextPath"  value="${pageContext.request.contextPath}"  />
<c:set var="goods"  value="${goodsMap.goods}"  />
<c:set var="imageFileList"  value="${goodsMap.imageFileList}"  />

<c:choose>
<c:when test='${not empty goods.goods_status}'>
<script type="text/javascript">
window.onload = function() {
    <c:if test='${not empty goods.goods_status}'>
        var frm = document.frm_mod_goods;
        frm.goods_status.value = frm.h_goods_status.value;
    </c:if>
};

function fn_modify_goods(goods_id, attribute) {
    var frm = document.frm_mod_goods;
    var value = "";

    // 폼 name과 일치하도록 속성값 매핑
    if(attribute == 'goods_sort') { value = frm.goods_sort.value; }
    else if(attribute == 'goods_title') { value = frm.goods_title.value; }
    else if(attribute == 'goods_writer') { value = frm.goods_writer.value; }
    else if(attribute == 'goods_publisher') { value = frm.goods_publisher.value; }
    else if(attribute == 'goods_price') { value = frm.goods_price.value; }
    else if(attribute == 'goods_sales_price') { value = frm.goods_sales_price.value; }
    else if(attribute == 'goods_point') { value = frm.goods_point.value; }
    else if(attribute == 'goods_published_date') { value = frm.goods_published_date.value; }
    else if(attribute == 'goods_total_page') { value = frm.goods_total_page.value; } // 수정됨
    else if(attribute == 'goods_isbn') { value = frm.goods_isbn.value; }
    else if(attribute == 'goods_delivery_price') { value = frm.goods_delivery_price.value; }
    else if(attribute == 'goods_delivery_date') { value = frm.goods_delivery_date.value; }
    else if(attribute == 'goods_status') { value = frm.goods_status.value; }
    else if(attribute == 'goods_contents_order') { value = frm.goods_contents_order.value; }
    else if(attribute == 'goods_writer_intro') { value = frm.goods_writer_intro.value; }
    else if(attribute == 'goods_intro') { value = frm.goods_intro.value; }
    else if(attribute == 'publisher_comment') { value = frm.publisher_comment.value; }
    else if(attribute == 'recommendation') { value = frm.recommendation.value; }

    $.ajax({
        type: "post",
        async: false,
        url: "${contextPath}/admin/goods/modifyGoodsInfo",
        data: { goods_id: goods_id, attribute: attribute, value: value },
        success: function(data) {
            if(data.trim() == 'mod_success') {
                alert("상품 정보를 수정했습니다.");
            } else if(data.trim() == 'failed') {
                alert("다시 시도해 주세요.");
            }
        },
        error: function(data) {
            alert("에러가 발생했습니다." + data);
        }
    });
}

function readURL(input, preview) {
    if (input.files && input.files[0]) {
        var reader = new FileReader();
        reader.onload = function(e) {
            $('#' + preview).attr('src', e.target.result);
        }
        reader.readAsDataURL(input.files[0]);
    }
}

var cnt = 1;
function fn_addFile() {
    $("#d_file").append("<br><input type='file' name='detail_image" + cnt + "' id='detail_image" + cnt + "' onchange=readURL(this,'previewImage" + cnt + "') />");
    $("#d_file").append("<img id='previewImage" + cnt + "' width=200 height=200 />");
    $("#d_file").append("<input type='button' value='추가' onClick=addNewImageFile('detail_image" + cnt + "','${imageFileList[0].goods_id}','detail_image') />");
    cnt++;
}

function modifyImageFile(fileId, goods_id, image_id, fileType) {
    var form = $('#FILE_FORM')[0];
    var formData = new FormData(form);
    formData.append("fileName", $('#' + fileId)[0].files[0]);
    formData.append("goods_id", goods_id);
    formData.append("image_id", image_id);
    formData.append("fileType", fileType);

    $.ajax({
        url: '${contextPath}/admin/goods/modifyGoodsImageInfo',
        processData: false,
        contentType: false,
        data: formData,
        type: 'POST',
        success: function(result) {
            alert("이미지를 수정했습니다!");
        }
    });
}

function addNewImageFile(fileId, goods_id, fileType) {
    var form = $('#FILE_FORM')[0];
    var formData = new FormData(form);
    formData.append("uploadFile", $('#' + fileId)[0].files[0]);
    formData.append("goods_id", goods_id);
    formData.append("fileType", fileType);

    $.ajax({
        url: '${contextPath}/admin/goods/addNewGoodsImage',
        processData: false,
        contentType: false,
        data: formData,
        type: 'post',
        success: function(result) {
            alert("이미지를 수정했습니다!");
        }
    });
}

function deleteImageFile(goods_id, image_id, imageFileName, trId) {
    var tr = document.getElementById(trId);
    $.ajax({
        type: "post",
        async: true,
        url: "${contextPath}/admin/goods/removeGoodsImage",
        data: { goods_id: goods_id, image_id: image_id, imageFileName: imageFileName },
        success: function(data) {
            alert("이미지를 삭제했습니다!!");
            tr.style.display = 'none';
        },
        error: function(data) {
            alert("에러가 발생했습니다." + data);
        }
    });
}
</script>

<form name="frm_mod_goods" method="post">
    <div class="clear"></div>
    <div id="container">
        <ul class="tabs">
            <li><a href="#tab1">상품정보</a></li>
            <li><a href="#tab2">상품목차</a></li>
            <li><a href="#tab3">상품저자소개</a></li>
            <li><a href="#tab4">상품소개</a></li>
            <li><a href="#tab5">출판사 상품 평가</a></li>
            <li><a href="#tab6">추천사</a></li>
            <li><a href="#tab7">상품이미지</a></li>
        </ul>
        <div class="tab_container">
            <div class="tab_content" id="tab1">
                <table>
                    <tr>
                        <td width="200">상품분류</td>
                        <td width="500">
                            <select name="goods_sort">
                                <c:choose>
                                    <c:when test="${goods.goods_sort=='컴퓨터와 인터넷'}">
                                        <option value="컴퓨터와 인터넷" selected>컴퓨터와 인터넷 </option>
                                        <option value="디지털 기기">디지털 기기 </option>
                                    </c:when>
                                    <c:when test="${goods.goods_sort=='디지털 기기'}">
                                        <option value="컴퓨터와 인터넷">컴퓨터와 인터넷 </option>
                                        <option value="디지털 기기" selected>디지털 기기 </option>
                                    </c:when>
                                </c:choose>
                            </select>
                        </td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_sort')"/>
                        </td>
                    </tr>
                    <tr>
                        <td>상품이름</td>
                        <td><input name="goods_title" type="text" size="40" value="${goods.goods_title}"/></td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_title')"/>
                        </td>
                    </tr>
                    <tr>
                        <td>저자</td>
                        <td><input name="goods_writer" type="text" size="40" value="${goods.goods_writer}"/></td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_writer')"/>
                        </td>
                    </tr>
                    <tr>
                        <td>출판사</td>
                        <td><input name="goods_publisher" type="text" size="40" value="${goods.goods_publisher}"/></td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_publisher')"/>
                        </td>
                    </tr>
                    <tr>
                        <td>상품정가</td>
                        <td><input name="goods_price" type="text" size="40" value="${goods.goods_price}"/></td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_price')"/>
                        </td>
                    </tr>
                    <tr>
                        <td>상품판매가격</td>
                        <td><input name="goods_sales_price" type="text" size="40" value="${goods.goods_sales_price}"/></td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_sales_price')"/>
                        </td>
                    </tr>
                    <tr>
                        <td>상품 구매 포인트</td>
                        <td><input name="goods_point" type="text" size="40" value="${goods.goods_point}"/></td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_point')"/>
                        </td>
                    </tr>
                    <tr>
                        <td>상품출판일</td>
                        <td><input name="goods_published_date" type="date" value="${goods.goods_published_date}"/></td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_published_date')"/>
                        </td>
                    </tr>
                    <tr>
                        <td>상품 총 페이지수</td>
                        <td><input name="goods_total_page" type="text" size="40" value="${goods.goods_total_page}"/></td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_total_page')"/>
                        </td>
                    </tr>
                    <tr>
                        <td>ISBN</td>
                        <td><input name="goods_isbn" type="text" size="40" value="${goods.goods_isbn}"/></td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_isbn')"/>
                        </td>
                    </tr>
                    <tr>
                        <td>상품 배송비</td>
                        <td><input name="goods_delivery_price" type="text" size="40" value="${goods.goods_delivery_price}"/></td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_delivery_price')"/>
                        </td>
                    </tr>
                    <tr>
                        <td>상품 도착 예정일</td>
                        <td><input name="goods_delivery_date" type="date" value="${goods.goods_delivery_date}"/></td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_delivery_date')"/>
                        </td>
                    </tr>
                    <tr>
                        <td>상품종류</td>
                        <td>
                            <select name="goods_status">
                                <option value="bestseller">베스트셀러</option>
                                <option value="steadyseller">스테디셀러</option>
                                <option value="newbook">신간</option>
                                <option value="on_sale">판매중</option>
                                <option value="buy_out" selected>품절</option>
                                <option value="out_of_print">절판</option>
                            </select>
                            <input type="hidden" name="h_goods_status" value="${goods.goods_status}"/>
                        </td>
                        <td>
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_status')"/>
                        </td>
                    </tr>
                </table>
            </div>
            <div class="tab_content" id="tab2">
                <h4>책목차</h4>
                <table>
                    <tr>
                        <td>상품목차</td>
                        <td><textarea rows="100" cols="80" name="goods_contents_order">${goods.goods_contents_order}</textarea></td>
                        <td>
                            &nbsp;&nbsp;&nbsp;&nbsp;
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_contents_order')"/>
                        </td>
                    </tr>
                </table>
            </div>
            <div class="tab_content" id="tab3">
                <h4>상품 저자 소개</h4>
                <p>
                    <table>
                        <tr>
                            <td>상품 저자 소개</td>
                            <td><textarea rows="100" cols="80" name="goods_writer_intro">${goods.goods_writer_intro}</textarea></td>
                            <td>
                                &nbsp;&nbsp;&nbsp;&nbsp;
                                <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_writer_intro')"/>
                            </td>
                        </tr>
                    </table>
                </p>
            </div>
            <div class="tab_content" id="tab4">
                <h4>상품소개</h4>
                <p>
                    <table>
                        <tr>
                            <td>상품소개</td>
                            <td><textarea rows="100" cols="80" name="goods_intro">${goods.goods_intro}</textarea></td>
                            <td>
                                &nbsp;&nbsp;&nbsp;&nbsp;
                                <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_intro')"/>
                            </td>
                        </tr>
                    </table>
                </p>
            </div>
            <div class="tab_content" id="tab5">
                <h4>출판사 상품 평가</h4>
                <p>
                    <table>
                        <tr>
                            <td><textarea rows="100" cols="80" name="goods_publisher_comment">${goods.goods_publisher_comment}</textarea></td>
                            <td>
                                &nbsp;&nbsp;&nbsp;&nbsp;
                                <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_publisher_comment')"/>
                            </td>
                        </tr>
                    </table>
                </p>
            </div>
            <div class="tab_content" id="tab6">
                <h4>추천사</h4>
                <table>
                    <tr>
                        <td>추천사</td>
                        <td><textarea rows="100" cols="80" name="goods_recommendation">${goods.goods_recommendation}</textarea></td>
                        <td>
                            &nbsp;&nbsp;&nbsp;&nbsp;
                            <input type="button" value="수정반영" onClick="fn_modify_goods('${goods.goods_id}','goods_recommendation')"/>
                        </td>
                    </tr>
                </table>
            </div>
            <div class="tab_content" id="tab7">
                <form id="FILE_FORM" method="post" enctype="multipart/form-data">
                    <h4>상품이미지</h4>
                    <table>
                        <c:forEach var="item" items="${imageFileList}" varStatus="itemNum">
                            <c:choose>
                                <c:when test="${item.fileType=='main_image'}">
                                    <tr>
                                        <td>메인 이미지</td>
                                        <td>
                                            <input type="file" id="main_image" name="main_image" onchange="readURL(this,'preview${itemNum.count}');"/>
                                            <input type="hidden" name="image_id" value="${item.image_id}"/>
                                            <br>
                                        </td>
                                        <td><img id="preview${itemNum.count}" width="200" height="200" src="${contextPath}/download?goods_id=${item.goods_id}&fileName=${item.fileName}"/></td>
                                        <td>&nbsp;&nbsp;&nbsp;&nbsp;</td>
                                        <td><input type="button" value="수정" onClick="modifyImageFile('main_image','${item.goods_id}','${item.image_id}','${item.fileType}')"/></td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <tr id="${itemNum.count-1}">
                                        <td>상세 이미지${itemNum.count-1}</td>
                                        <td>
                                            <input type="file" name="detail_image" id="detail_image" onchange="readURL(this,'preview${itemNum.count}');"/>
                                            <input type="hidden" name="image_id" value="${item.image_id}"/>
                                            <br>
                                        </td>
                                        <td><img id="preview${itemNum.count}" width="200" height="200" src="${contextPath}/download?goods_id=${item.goods_id}&fileName=${item.fileName}"></td>
                                        <td>&nbsp;&nbsp;&nbsp;&nbsp;</td>
                                        <td>
                                            <input type="button" value="수정" onClick="modifyImageFile('detail_image','${item.goods_id}','${item.image_id}','${item.fileType}')"/>
                                            <input type="button" value="삭제" onClick="deleteImageFile('${item.goods_id}','${item.image_id}','${item.fileName}','${itemNum.count-1}')"/>
                                        </td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                        </c:forEach>
                        <tr align="center">
                            <td colspan="3">
                                <div id="d_file"></div>
                            </td>
                        </tr>
                        <tr>
                            <td align="center" colspan="2">
                                <input type="button" value="이미지파일추가하기" onClick="fn_addFile()"/>
                            </td>
                        </tr>
                    </table>
                </form>
            </div>
            <div class="clear"></div>
        </div>
    </div>
</form>