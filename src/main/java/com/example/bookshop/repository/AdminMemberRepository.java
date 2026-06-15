package com.example.bookshop.repository;

import com.example.bookshop.dto.MemberDto;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.BeanPropertyRowMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Repository
@RequiredArgsConstructor
public class AdminMemberRepository {

    private final JdbcTemplate jdbcTemplate;

    public List<MemberDto> listMember(Map<String, Object> map) {
        String beginDate = map.get("beginYear") + "-" + String.format("%02d", Integer.parseInt(map.get("beginMonth").toString())) + "-" + String.format("%02d", Integer.parseInt(map.get("beginDay").toString()));
        String endDate = map.get("endYear") + "-" + String.format("%02d", Integer.parseInt(map.get("endMonth").toString())) + "-" + String.format("%02d", Integer.parseInt(map.get("endDay").toString()));

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT * FROM ( ");
        sql.append("    SELECT rowNum as recNum, t.* FROM ( ");
        sql.append("        SELECT member_id, member_pw, member_name, member_gender, member_birth_y, member_birth_m, member_birth_d, member_birth_gn, ");
        sql.append("               tel1, tel2, tel3, hp1, hp2, hp3, smssts_yn, email1, email2, emailsts_yn, zipcode, roadAddress, ");
        sql.append("               jibunAddress, namujiAddress, del_yn, joindate AS joinDate "); // ★ 별칭 필수
        sql.append("        FROM t_shopping_member ");
        sql.append("        WHERE TO_CHAR(joindate, 'yyyy-mm-dd') BETWEEN ? AND ? ");
        
        List<Object> params = new ArrayList<>();
        params.add(beginDate);
        params.add(endDate);

        if (map.get("search_type") != null && map.get("search_word") != null && !map.get("search_word").toString().isEmpty()) {
            String type = (String) map.get("search_type");
            String word = (String) map.get("search_word");
            sql.append(" AND ").append(type).append(" LIKE ? ");
            params.add("%" + word + "%");
        }
        
        sql.append("        ORDER BY joindate DESC ");
        sql.append("    ) t ");
        sql.append(") WHERE recNum BETWEEN (? - 1) * 100 + (? - 1) * 10 + 1 AND (? - 1) * 100 + (? * 10) ");
        
        int chapter = Integer.parseInt(map.getOrDefault("chapter", "1").toString());
        int pageNum = Integer.parseInt(map.getOrDefault("pageNum", "1").toString());
        params.add(chapter); params.add(pageNum);
        params.add(chapter); params.add(pageNum);
        System.out.println(">>> 검색 시작일(beginDate): " + beginDate);
System.out.println(">>> 검색 종료일(endDate): " + endDate);
System.out.println(">>> 최종 SQL: " + sql.toString());
System.out.println(">>> 넘어온 검색 조건: " + map);
        
        return jdbcTemplate.query(sql.toString(), new BeanPropertyRowMapper<>(MemberDto.class), params.toArray());
    }

    public MemberDto memberDetail(String member_id) {
        String sql = "SELECT *, joindate AS joinDate FROM t_shopping_member WHERE member_id = ?";
        try {
            return jdbcTemplate.queryForObject(sql, new BeanPropertyRowMapper<>(MemberDto.class), member_id);
        } catch (Exception e) {
            return null;
        }
    }

    public void modifyMemberInfo(Map<String, Object> map) {
        StringBuilder sql = new StringBuilder("UPDATE t_shopping_member SET ");
        List<Object> params = new ArrayList<>();
        List<String> setClauses = new ArrayList<>();
        String[] fields = {"member_pw", "member_gender", "member_birth_y", "member_birth_m", "member_birth_d", "tel1", "tel2", "tel3", "hp1", "hp2", "hp3", "smssts_yn", "email1", "email2", "emailsts_yn", "zipcode", "roadAddress", "jibunAddress", "namujiAddress", "del_yn"};

        for (String field : fields) {
            Object value = map.get(field);
            if (value != null && !value.toString().isEmpty()) {
                setClauses.add(field + " = ?");
                params.add(value);
            }
        }
        sql.append(String.join(", ", setClauses));
        sql.append(" WHERE member_id = ?");
        params.add(map.get("member_id"));
        jdbcTemplate.update(sql.toString(), params.toArray());
    }
}