<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<script type="text/javascript">
// 회원 정보 수정 요청 함수
function fn_modify_member_info() {
    const frm = document.form_member;
    
    if (!frm.member_pw.value) {
        alert("비밀번호를 입력해주세요.");
        frm.member_pw.focus();
        return false;
    }
    
    if (confirm("회원 정보를 수정하시겠습니까?")) {
        frm.method = "post";
        frm.action = "${contextPath}/mypage/modifyMyInfo"; 
        frm.submit();
    }
}
</script>

<h3>나의 정보 수정</h3>
<form name="form_member">
    <table class="list_view">
        <tbody>
            <tr class="dot_line">
                <td class="fixed_join">아이디</td>
                <td>
                    <input type="text" name="member_id" value="${memberInfo.member_id}" size="20" readonly style="background-color: #eee;" />
                </td>
            </tr>
            
            <tr class="dot_line">
                <td class="fixed_join">비밀번호</td>
                <td>
                    <input type="password" name="member_pw" size="20" required />
                    <small style="color: #666; margin-left: 10px;">* 정보 수정을 위해 비밀번호를 입력해주세요.</small>
                </td>
            </tr>
            
            <tr class="dot_line">
                <td class="fixed_join">이름</td>
                <td>
                    <input type="text" name="member_name" value="${memberInfo.member_name}" size="20" readonly style="background-color: #eee;" />
                </td>
            </tr>
            
            <tr class="dot_line">
                <td class="fixed_join">성별</td>
                <td>
                    <input type="radio" name="member_gender" id="gender_M" value="1" <c:if test="${memberInfo.member_gender == '1'}">checked</c:if> disabled /> 
                    <label for="gender_M">남성</label> &nbsp;&nbsp;&nbsp;
                    <input type="radio" name="member_gender" id="gender_F" value="2" <c:if test="${memberInfo.member_gender == '2'}">checked</c:if> disabled /> 
                    <label for="gender_F">여성</label>
                </td>
            </tr>
            
            <tr class="dot_line">
                <td class="fixed_join">법정생년월일</td>
                <td>
                    <input type="text" size="4" value="${memberInfo.member_birth_y}" readonly style="width:50px; background-color: #eee; text-align:center;"/> 년
                    <input type="text" size="2" value="${memberInfo.member_birth_m}" readonly style="width:30px; background-color: #eee; text-align:center;"/> 월
                    <input type="text" size="2" value="${memberInfo.member_birth_d}" readonly style="width:30px; background-color: #eee; text-align:center;"/> 일
                    &nbsp;&nbsp;&nbsp;
                    <input type="radio" name="member_birth_gn" id="birth_S" value="2" <c:if test="${memberInfo.member_birth_gn == '2'}">checked</c:if> disabled /> <label for="birth_S">양력</label> &nbsp;&nbsp;
                    <input type="radio" name="member_birth_gn" id="birth_L" value="1" <c:if test="${memberInfo.member_birth_gn == '1'}">checked</c:if> disabled /> <label for="birth_L">음력</label>
                </td>
            </tr>
            
            <tr class="dot_line">
                <td class="fixed_join">휴대폰번호</td>
                <td>
                    <select name="hp1" id="hp1">
                        <option value="010" selected>010</option>
                    </select> - 
                    <input size="5" type="text" name="hp2" value="${memberInfo.hp2}" maxlength="4" required oninput="this.value=this.value.replace(/[^0-9]/g,'')"> - 
                    <input size="5" type="text" name="hp3" value="${memberInfo.hp3}" maxlength="4" required oninput="this.value=this.value.replace(/[^0-9]/g,'')">
                    <br><br>
                    <input type="checkbox" name="smssts_yn" id="smssts_yn" value="Y" <c:if test="${memberInfo.smssts_yn == 'Y'}">checked</c:if> />
                    <label for="smssts_yn">쇼핑몰에서 발송하는 SMS 소식을 수신합니다.</label>
                </td>
            </tr>
            
            <tr class="dot_line">
                <td class="fixed_join">이메일</td>
                <td>
                    <input type="text" name="email1" value="${memberInfo.email1}" size="15" required /> @ 
                    <input type="text" name="email2" value="${memberInfo.email2}" size="20" required />
                    <br><br>
                    <input type="checkbox" name="emailsts_yn" id="emailsts_yn" value="Y" <c:if test="${memberInfo.emailsts_yn == 'Y'}">checked</c:if> />
                    <label for="emailsts_yn">쇼핑몰에서 발송하는 이메일 소식을 수신합니다.</label>
                </td>
            </tr>
            
            <tr class="dot_line">
                <td class="fixed_join">주소</td>
                <td>
                    <input type="text" id="zipcode" name="zipcode" value="${memberInfo.zipcode}" size="10" readonly /> 
                    <input type="button" value="우편번호검색" /><br><br>
                    도로명 주소: <input type="text" id="roadAddress" name="roadAddress" value="${memberInfo.roadAddress}" size="50" readonly /><br><br>
                    지번 주소: &nbsp;&nbsp;&nbsp;<input type="text" id="jibunAddress" name="jibunAddress" value="${memberInfo.jibunAddress}" size="50" readonly /><br><br>
                    나머지 주소: <input type="text" id="namujiAddress" name="namujiAddress" value="${memberInfo.namujiAddress}" size="50" />
                </td>
            </tr>
        </tbody>
    </table>
    
    <div class="clear"></div>
    <br><br>
    
    <div style="text-align: center;">
        <input type="button" onclick="fn_modify_member_info()" value="수정하기" style="padding: 10px 20px; font-weight: bold; cursor: pointer;" />
        <input type="button" onclick="history.back()" value="취소" style="padding: 10px 20px; cursor: pointer;" />
    </div>
</form>
<div class="clear"></div>