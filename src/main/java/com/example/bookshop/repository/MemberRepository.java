package com.example.bookshop.repository;

import com.example.bookshop.dto.MemberDto;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.BeanPropertyRowMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.BeanPropertySqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Map;

@Repository
@RequiredArgsConstructor
public class MemberRepository {

    private final JdbcTemplate jdbcTemplate;
    private final NamedParameterJdbcTemplate namedParameterJdbcTemplate;

    // 1. 로그인
    public MemberDto login(Map<String, Object> loginMap) {
        String sql = "SELECT * FROM t_shopping_member WHERE member_id = ? AND member_pw = ?";
        return jdbcTemplate.queryForObject(sql, new BeanPropertyRowMapper<>(MemberDto.class), 
                loginMap.get("member_id"), loginMap.get("member_pw"));
    }

    // 2. 아이디 중복 체크
    public String selectOverlappedID(String id) {
        String sql = "SELECT decode(count(*), 1, 'true', 0, 'false') FROM t_shopping_member WHERE member_id = ?";
        return jdbcTemplate.queryForObject(sql, String.class, id);
    }

    // 3. 회원 가입 (파라미터가 많으므로 NamedParameterJdbcTemplate 사용)
    public void insertNewMember(MemberDto memberDto) {
        String sql = "INSERT INTO t_shopping_member(member_id, member_pw, member_name, member_gender, " +
                     "member_birth_y, member_birth_m, member_birth_d, member_birth_gn, tel1, tel2, tel3, " +
                     "hp1, hp2, hp3, smssts_yn, email1, email2, emailsts_yn, zipcode, roadAddress, " +
                     "jibunAddress, namujiAddress) " +
                     "VALUES(:member_id, :member_pw, :member_name, :member_gender, :member_birth_y, " +
                     ":member_birth_m, :member_birth_d, :member_birth_gn, :tel1, :tel2, :tel3, :hp1, :hp2, " +
                     ":hp3, :smssts_yn, :email1, :email2, :emailsts_yn, :zipcode, :roadAddress, " +
                     ":jibunAddress, :namujiAddress)";
        
        // DTO 필드명과 SQL의 :이름이 같으면 자동으로 매핑됩니다.
        namedParameterJdbcTemplate.update(sql, new BeanPropertySqlParameterSource(memberDto));
    }
}