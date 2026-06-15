<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8" isELIgnored="false" %>  
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="contextPath" value="${pageContext.request.contextPath}" />

<%-- 💡 보안 최신화: HTTPS 프로토콜이 적용된 최신 다음/카카오 우편번호 스크립트 주소로 교체 --%>
<script src="https://t1.daumcdn.net/mapjsapi/bundle/postcode/prod/postcode.v2.js"></script>

<c:choose>
    <c:when test="${modified_personal_info == true}">
        <script type="text/javascript">
        // 💡 구조 단순화: 구형 window.onload 대신 표준 이벤트 리스너로 안전하게 실행 환경 보장
        window.addEventListener('DOMContentLoaded', function() {
            initModifiedData();
            alert("회원 정보가 수정되었습니다.");
        });

        function initModifiedData(){
            const frm_mod_member = document.frm_mod_member;
            
            // 일반 전화번호 데이터 기본 선택 처리 (존재할 경우에만)
            if (frm_mod_member.h_tel1 && frm_mod_member.tel1) {
                const h_tel1 = frm_mod_member.h_tel1.value;
                frm_mod_member.tel1.value = h_tel1;
            }

        }
        </script>
    </c:when>
	<c:otherwise>
        <script type="text/javascript">
        // 💡 수정 정보가 없을 때(최초 진입 시) 실행될 기본 데이터 로드 구조
        window.addEventListener('DOMContentLoaded', function() {
            initDefaultData();
        });

        function initDefaultData(){
            const frm_mod_member = document.frm_mod_member;
            
            // 일반 전화번호 데이터 기본 선택 처리
            if (frm_mod_member.h_tel1 && frm_mod_member.tel1) {
                const h_tel1 = frm_mod_member.h_tel1.value;
                frm_mod_member.tel1.value = h_tel1;
            }
            
            <%-- 
              💡 010 단일화 반영 철칙:
              최초 로드 시에도 hp1 분할 매핑용 레거시 스크립트는 완전히 배제합니다.
            --%>
        }
        </script>
    </c:otherwise>
</c:choose>

<script type="text/javascript">
    // 💡 다음/카카오 우편번호 서비스 팝업 구동 함수
    function execDaumPostcode() {
        new daum.Postcode({
            oncomplete: function(data) {
                // 💡 var 선언자를 모던 스펙(let, const)으로 개정하여 전역 오염 방지
                let fullRoadAddr = data.roadAddress; 
                let extraRoadAddr = ''; 

                // 법정동명이 있을 경우 추가 (법정리는 제외)
                if(data.bname !== '' && /[동|로|가]$/g.test(data.bname)){
                    extraRoadAddr += data.bname;
                }
                // 건물명이 있고, 공동주택일 경우 추가
                if(data.buildingName !== '' && data.apartment === 'Y'){
                   extraRoadAddr += (extraRoadAddr !== '' ? ', ' + data.buildingName : data.buildingName);
                }
                // 도로명, 지번 조합형 주소가 있을 경우 괄호 추가
                if(extraRoadAddr !== ''){
                    extraRoadAddr = ' (' + extraRoadAddr + ')';
                }
                // 최종 도로명 주소 문자열 완성
                if(fullRoadAddr !== ''){
                    fullRoadAddr += extraRoadAddr;
                }

                // 💡 DOM 객체 매핑 및 가독성 유지
                document.getElementById('zipcode').value = data.zonecode; 
                document.getElementById('roadAddress').value = fullRoadAddr;
                document.getElementById('jibunAddress').value = data.jibunAddress;

                // 사용자가 '선택 안함'을 클릭한 경우 예상 주소 안내 처리
                const guideBox = document.getElementById('guide');
                if(data.autoRoadAddress) {
                    let expRoadAddr = data.autoRoadAddress + extraRoadAddr;
                    guideBox.innerHTML = '(예상 도로명 주소 : ' + expRoadAddr + ')';
                } else if(data.autoJibunAddress) {
                    let expJibunAddr = data.autoJibunAddress;
                    guideBox.innerHTML = '(예상 지번 주소 : ' + expJibunAddr + ')';
                } else {
                    guideBox.innerHTML = '';
                }
            }
        }).open();
    }
</script>
<script>
function fn_modify_member_info(member_id, mod_type){
    // 💡 전역 오염 차단: 내부에서 사용할 모든 변수들을 로컬 변수로 명확히 선언
    let value = "";
    let value_y = "", value_m = "", value_d = "", value_gn = "";
    let value_tel1 = "", value_tel2 = "", value_tel3 = "";
    let value_email1 = "", value_email2 = "", value_emailsts_yn = "";
    let value_zipcode = "", value_roadAddress = "", value_jibunAddress = "", value_namujiAddress = "";
    
    const frm_mod_member = document.frm_mod_member;
    
    // 1. 비밀번호 수정
    if(mod_type == 'member_pw'){
        value = frm_mod_member.member_pw.value;
        
    // 2. 성별 수정
    } else if(mod_type == 'member_gender'){
        const member_gender = frm_mod_member.member_gender;
        for(let i = 0; i < member_gender.length; i++){
            if(member_gender[i].checked){
                value = member_gender[i].value;
                break;
            } 
        }
        
    // 3. 생년월일 수정
    } else if(mod_type == 'member_birth'){
        const member_birth_y = frm_mod_member.member_birth_y;
        const member_birth_m = frm_mod_member.member_birth_m;
        const member_birth_d = frm_mod_member.member_birth_d;
        const member_birth_gn = frm_mod_member.member_birth_gn;
        
        for(let i = 0; i < member_birth_y.length; i++){
            if(member_birth_y[i].selected){ value_y = member_birth_y[i].value; break; } 
        }
        for(let i = 0; i < member_birth_m.length; i++){
            if(member_birth_m[i].selected){ value_m = member_birth_m[i].value; break; } 
        }
        for(let i = 0; i < member_birth_d.length; i++){
            if(member_birth_d[i].selected){ value_d = member_birth_d[i].value; break; } 
        }
        for(let i = 0; i < member_birth_gn.length; i++){
            if(member_birth_gn[i].checked){ value_gn = member_birth_gn[i].value; break; } 
        }
        value = value_y + "," + value_m + "," + value_d + "," + value_gn;
        
    // 4. 일반 유선전화 수정
    } else if(mod_type == 'tel'){
        const tel1 = frm_mod_member.tel1;
        const tel2 = frm_mod_member.tel2;
        const tel3 = frm_mod_member.tel3;
        
        for(let i = 0; i < tel1.length; i++){
            if(tel1[i].selected){ value_tel1 = tel1[i].value; break; } 
        }
        value_tel2 = tel2.value;
        value_tel3 = tel3.value;
        value = value_tel1 + "," + value_tel2 + "," + value_tel3;
        
    // 5. 휴대폰 번호 수정 (💡 010 단일화 철칙 연동 대개조)
    } else if(mod_type == 'hp'){
        // 레거시 hp1, hp2, hp3 추적 루프를 전부 폐기하고 단일 필드 'hp' 통째로 추출
        const hp = frm_mod_member.hp.value;
        const smssts_yn = frm_mod_member.smssts_yn.checked ? "Y" : "N"; // boolean 대신 텍스트 규격 안정화
        
        // 서버 컨트롤러(StringTokenizer 구문 등)의 호환성을 유지하기 위해 포맷팅 규칙 제공
        value = hp + "," + smssts_yn;
        
    // 6. 이메일 수정
    } else if(mod_type == 'email'){
        const email1 = frm_mod_member.email1;
        const email2 = frm_mod_member.email2;
        const emailsts_yn = frm_mod_member.emailsts_yn.checked ? "Y" : "N";
        
        value_email1 = email1.value;
        value_email2 = email2.value;
        value = value_email1 + "," + value_email2 + "," + value_emailsts_yn;
        
    // 7. 주소 수정
    } else if(mod_type == 'address'){
        const zipcode = frm_mod_member.zipcode;
        const roadAddress = frm_mod_member.roadAddress;
        const jibunAddress = frm_mod_member.jibunAddress;
        const namujiAddress = frm_mod_member.namujiAddress;
        
        value_zipcode = zipcode.value;
        value_roadAddress = roadAddress.value;
        value_jibunAddress = jibunAddress.value;
        value_namujiAddress = namujiAddress.value;
        
        value = value_zipcode + "," + value_roadAddress + "," + value_jibunAddress + "," + value_namujiAddress;
    }
 
    // 💡 최신화 Ajax 구동 블록
    $.ajax({
        type : "post",
        async : false, 
        // 💡 주소 교정: localhost 포트 및 고정 컨텍스트명을 지우고 `${contextPath}` 동적 변수로 유연화
        url : "${contextPath}/admin/member/modifyMemberInfo.do",
        data : {
            member_id : member_id,
            mod_type : mod_type,
            value : value
        },
        success : function(data, textStatus) {
            if(data.trim() == 'mod_success'){
                alert("회원 정보를 수정했습니다.");
            } else if(data.trim() == 'failed'){
                alert("다시 시도해 주세요.");   
            }
        },
        error : function(data, textStatus) {
            alert("에러가 발생했습니다. 관리자에게 문의하세요.");
        }
    }); //end ajax
}
function fn_delete_member(member_id, del_yn){
    const frm_mod_member = document.frm_mod_member;
    
    // 💡 안전성 강화: const 선언자 도입 및 hidden 타입 명시로 UI 깨짐 사전 방지
    const i_member_id = document.createElement("input");
    const i_del_yn    = document.createElement("input");
    
    i_member_id.type = "hidden";
    i_del_yn.type    = "hidden";
    
    i_member_id.name = "member_id";
    i_del_yn.name    = "del_yn";
    
    i_member_id.value = member_id;
    i_del_yn.value    = del_yn;
    
    frm_mod_member.appendChild(i_member_id);
    frm_mod_member.appendChild(i_del_yn);
    
    frm_mod_member.method = "post";
    // 💡 경로 최신화: 고정된 구형 프로젝트명을 지우고 동적 변수인 ${contextPath}로 슬림화
    frm_mod_member.action = "${contextPath}/admin/member/deleteMember.do";
    frm_mod_member.submit();
}
</script>
<%-- 💡 철칙 준수: 전체 레이아웃 시스템을 파괴하는 독립 <body> 태그는 영구 삭제 --%>
<h3>내 상세 정보</h3>
<form name="frm_mod_member">
    <%-- 💡 전화번호 청산 규칙: 기존 유선전화용 hidden 태그(h_tel1) 완벽 삭제 --%>

    <div id="detail_table">
        <table>
            <tbody>
                <tr class="dot_line">
                    <td class="fixed_join">아이디</td>
                    <td>
                        <input name="member_id" type="text" size="20" value="${member_info.member_id}" disabled />
                    </td>
                    <td>
                        <input type="button" value="수정하기" disabled onClick="fn_modify_member_info('${member_info.member_id}','member_name')" />
                    </td>
                </tr>
                <tr class="dot_line">
                    <td class="fixed_join">비밀번호</td>
                    <td>
                        <input name="member_pw" type="password" size="20" value="${member_info.member_pw}" />
                    </td>
                    <td>
                        <input type="button" value="수정하기" onClick="fn_modify_member_info('${member_info.member_id}','member_pw')" />
                    </td>
                </tr>
                <tr class="dot_line">
                    <td class="fixed_join">이름</td>
                    <td>
                        <input name="member_name" type="text" size="20" value="${member_info.member_name}" disabled />
                    </td>
                    <td>
                        <input type="button" value="수정하기" disabled onClick="fn_modify_member_info('${member_info.member_id}','member_name')" />
                    </td>
                </tr>
                <tr class="dot_line">
                    <td class="fixed_join">성별</td>
                    <td>
                        <c:choose>
                            <c:when test="${member_info.member_gender == '101'}">
                                <input type="radio" name="member_gender" value="102" /> 여성&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
                                <input type="radio" name="member_gender" value="101" checked />남성
                            </c:when>
                            <c:otherwise>
                                <input type="radio" name="member_gender" value="102" checked /> 여성&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
                                <input type="radio" name="member_gender" value="101" />남성
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <input type="button" value="수정하기" onClick="fn_modify_member_info('${member_info.member_id}','member_gender')" />
                    </td>
                </tr>
                <tr class="dot_line">
                    <td class="fixed_join">법정생년월일</td>
                    <td>
                        <select name="member_birth_y">
                            <c:forEach var="i" begin="1" end="100">
                                <c:choose>
                                    <c:when test="${member_info.member_birth_y == 1920 + i}">
                                        <option value="${1920 + i}" selected>${1920 + i}</option>
                                    </c:when>
                                    <c:otherwise>
                                        <option value="${1920 + i}">${1920 + i}</option>
                                    </c:otherwise>
                                </c:choose>
                            </c:forEach>
                        </select>년 
                        <select name="member_birth_m">
                            <c:forEach var="i" begin="1" end="12">
                                <c:choose>
                                    <c:when test="${member_info.member_birth_m == i}">
                                        <option value="${i}" selected>${i}</option>
                                    </c:when>
                                    <c:otherwise>
                                        <option value="${i}">${i}</option>
                                    </c:otherwise>
                                </c:choose>
                            </c:forEach>
                        </select>월 
                        <select name="member_birth_d">
                            <c:forEach var="i" begin="1" end="31">
                                <c:choose>
                                    <c:when test="${member_info.member_birth_d == i}">
                                        <option value="${i}" selected>${i}</option>
                                    </c:when>
                                    <c:otherwise>
                                        <option value="${i}">${i}</option>
                                    </c:otherwise>
                                </c:choose>
                            </c:forEach>
                        </select>일 
                        &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
                        <c:choose>
                            <c:when test="${member_info.member_birth_gn == '2'}"> 
                                <input type="radio" name="member_birth_gn" value="2" checked />양력 &nbsp;&nbsp;&nbsp; 
                                <input type="radio" name="member_birth_gn" value="1" />음력
                            </c:when>
                            <c:otherwise>
                                <input type="radio" name="member_birth_gn" value="2" />양력 &nbsp;&nbsp;&nbsp; 
                                <input type="radio" name="member_birth_gn" value="1" checked />음력
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <input type="button" value="수정하기" onClick="fn_modify_member_info('${member_info.member_id}','member_birth')" />
                    </td>
                </tr>
                <tr class="dot_line">
                    <td class="fixed_join">휴대폰번호</td>
                    <td>
                        <input type="text" name="hp" size="20" value="${member_info.hp}" placeholder="예시: 010-1234-5678" /><br><br>
                        <c:choose> 
                            <c:when test="${member_info.smssts_yn == 'Y' or member_info.smssts_yn == 'true'}">
                                <input type="checkbox" name="smssts_yn" value="Y" checked /> 쇼핑몰에서 발송하는 SMS 소식을 수신합니다.
                            </c:when>
                            <c:otherwise>
                                <input type="checkbox" name="smssts_yn" value="Y" /> 쇼핑몰에서 발송하는 SMS 소식을 수신합니다.
                            </c:otherwise>
                        </c:choose>    
                    </td>
					<td>
                        <input type="button" value="수정하기" onClick="fn_modify_member_info('${member_info.member_id}','hp')" />
                    </td>   
                </tr>
                <tr class="dot_line">
                    <td class="fixed_join">이메일(e-mail)</td>
                    <td>
                        <input type="text" name="email1" size="10" value="${member_info.email1}" /> @ 
                        <input type="text" size="10" name="email2" value="${member_info.email2}" /> 
                        <select name="select_email2" title="직접입력">
                            <option value="non">직접입력</option>
                            <option value="naver.com">naver.com</option>
                            <option value="daum.net">daum.net</option>
                            <option value="gmail.com">gmail.com</option>
                            <option value="nate.com">nate.com</option>
                        </select><br><br> 
                        <c:choose> 
                            <c:when test="${member_info.emailsts_yn == 'Y' or member_info.emailsts_yn == 'true'}">
                                <input type="checkbox" name="emailsts_yn" value="Y" checked /> 쇼핑몰에서 발송하는 e-mail을 수신합니다.
                            </c:when>
                            <c:otherwise>
                                <input type="checkbox" name="emailsts_yn" value="Y" /> 쇼핑몰에서 발송하는 e-mail을 수신합니다.
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <input type="button" value="수정하기" onClick="fn_modify_member_info('${member_info.member_id}','email')" />
                    </td>
                </tr>
                <tr class="dot_line">
                    <td class="fixed_join">주소</td>
                    <td>
                        <input type="text" id="zipcode" name="zipcode" size="5" value="${member_info.zipcode}" /> 
                        <a href="javascript:execDaumPostcode()">우편번호검색</a>
                        <br>
                        <p> 
                           <%-- 💡 버그 교정: ID값과 일치하도록 라벨 제목 위치 전면 정상화 --%>
                           도로명 주소:<br><input type="text" id="roadAddress" name="roadAddress" size="50" value="${member_info.roadAddress}"><br><br>
                           지번 주소: <br><input type="text" id="jibunAddress" name="jibunAddress" size="50" value="${member_info.jibunAddress}"><br><br>
                           나머지 주소: <br><input type="text" name="namujiAddress" size="50" value="${member_info.namujiAddress}" />
                           <span id="guide" style="color:#999"></span>
                        </p>
                    </td>
                    <td>
                        <input type="button" value="수정하기" onClick="fn_modify_member_info('${member_info.member_id}','address')" />
                    </td>
                </tr>
            </tbody>
        </table>
    </div>
    
    <div class="clear">
        <br><br>
        <table align="center">
            <tr>
                <td>
                    <input type="hidden" name="command" value="modify_my_info" /> 
                    <c:choose>
                        <c:when test="${member_info.del_yn == 'Y'}">
                            <input type="button" value="회원복원" onClick="fn_delete_member('${member_info.member_id}','N')">   
                        </c:when>
                        <c:when test="${member_info.del_yn == 'N'}">
                            <input type="button" value="회원탈퇴" onClick="fn_delete_member('${member_info.member_id}','Y')">
                        </c:when>
                    </c:choose>
                </td>
            </tr>
        </table>
    </div>
</form> 