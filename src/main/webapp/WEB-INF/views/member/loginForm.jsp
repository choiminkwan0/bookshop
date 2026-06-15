<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<c:if test="${not empty message}">
    <script>
        window.onload = function () {
            alert("아이디 또는 비밀번호가 올바르지 않습니다.");
        };
    </script>
</c:if>

<h3>회원 로그인</h3>

<div id="detail_table">

    <form action="${contextPath}/member/login"
          method="post">

        <table>

            <tr>
                <td>아이디</td>
                <td>
                    <input type="text"
                           id="memberId"
                           name="memberId"
                           required />
                </td>
            </tr>

            <tr>
                <td>비밀번호</td>
                <td>
                    <input type="password"
                           id="memberPw"
                           name="memberPw"
                           required />
                </td>
            </tr>

        </table>

        <br>

        <input type="submit" value="로그인">
        <input type="reset" value="초기화">

        <br><br>

        <a href="#">아이디 찾기</a> |
        <a href="#">비밀번호 찾기</a> |
        <a href="${contextPath}/member/addMember.do">회원가입</a> |
        <a href="#">고객센터</a>

    </form>

</div>