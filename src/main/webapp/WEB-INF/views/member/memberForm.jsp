<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://t1.daumcdn.net/mapjsapi/bundle/postcode/prod/postcode.v2.js"></script>

<script>

// 아이디 중복체크
function fn_overlapped(){

    var _id = $("#_memberId").val();

    if(_id == ''){
        alert("ID를 입력하세요");
        return;
    }

    $.ajax({
        type: "post",
        url: "${contextPath}/member/check-duplicate",
        data: { id: _id },

        success: function(data){

            if(data == 'false'){
                alert("사용 가능한 ID입니다.");

                $("#btnOverlapped").prop("disabled", true);
                $("#_memberId").prop("disabled", true);

                $("#member_id").val(_id);

            } else {
                alert("이미 사용중인 ID입니다.");
            }
        },

        error: function(){
            alert("에러 발생");
        }
    });
}

// 제출 체크
function validateJoinForm(){

    if($("#member_id").val() == ""){
        alert("아이디 중복체크를 해주세요");
        return false;
    }

    return true;
}

</script>

<div>

<h3>회원가입</h3>

<form action="${contextPath}/member/join"
      method="post"
      onsubmit="return validateJoinForm()">

    <table>

        <tr>
            <td>아이디</td>
            <td>
                <input type="text" id="_memberId" />

                <input type="hidden"
                       name="member_id"
                       id="member_id" />

                <button type="button"
                        id="btnOverlapped"
                        onclick="fn_overlapped()">
                    중복체크
                </button>
            </td>
        </tr>

        <tr>
            <td>비밀번호</td>
            <td>
                <input type="password" name="member_pw" required />
            </td>
        </tr>

        <tr>
            <td>이름</td>
            <td>
                <input type="text" name="member_name" required />
            </td>
        </tr>

        <tr>
            <td>성별</td>
            <td>
                <input type="radio" name="member_gender" value="101" checked>남
                <input type="radio" name="member_gender" value="102">여
            </td>
        </tr>

        <tr>
            <td>휴대폰</td>
            <td>
                <select name="hp1"><option value="010">010</option></select>
                <input type="text" name="hp2" maxlength="4">
                <input type="text" name="hp3" maxlength="4">
            </td>
        </tr>

        <tr>
            <td>이메일</td>
            <td>
                <input type="text" name="email1"> @
                <input type="text" name="email2">
            </td>
        </tr>

        <tr>
            <td>주소</td>
            <td>
                <input type="text" id="zipcode" name="zipcode" readonly><br>
                <input type="text" id="roadAddress" name="roadAddress" readonly><br>
                <input type="text" id="jibunAddress" name="jibunAddress" readonly><br>
                <input type="text" name="namujiAddress">
            </td>
        </tr>

    </table>

    <input type="submit" value="회원가입">

</form>

</div>