package com.example.bookshop.repository;

import com.example.bookshop.dto.MemberDto;
import com.example.bookshop.dto.OrderDto;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.BeanPropertyRowMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Repository
@RequiredArgsConstructor
public class AdminOrderRepository {

    private final JdbcTemplate jdbcTemplate;

    // 1. 주문 목록 조회 (페이징 및 동적 검색 - MyBatis selectNewOrderList 대응)
    public List<OrderDto> selectNewOrderList(Map<String, Object> map) {
        // 1. 파라미터 안전하게 정수로 변환
        int section = Integer.parseInt(map.getOrDefault("section", "1").toString());
        int pageNum = Integer.parseInt(map.getOrDefault("pageNum", "1").toString());
        
        // 2. 페이징 계산 (Java에서 미리 계산하여 음수 발생 원천 차단)
        int startNum = (section - 1) * 100 + (pageNum - 1) * 10 + 1;
        int endNum = startNum + 9;
    
        String beginDate = (String) map.getOrDefault("beginDate", "2000-01-01");
        String endDate = (String) map.getOrDefault("endDate", "2099-12-31");
    
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT * FROM ( ");
        sql.append("    SELECT rowNum as recNum, t.* FROM ( ");
        sql.append("        SELECT * FROM t_shopping_order ");
        sql.append("        WHERE to_char(pay_order_time,'yyyy-mm-dd') BETWEEN ? AND ? ");
        
        List<Object> params = new ArrayList<>();
        params.add(beginDate);
        params.add(endDate);
    
        // 검색 조건 처리
        if (map.get("search_type") != null && map.get("search_word") != null) {
            String type = (String) map.get("search_type");
            if (type.matches("orderer_id|orderer_name|orderer_hp_num")) {
                sql.append(" AND ").append(type).append(" = ? ");
                params.add(map.get("search_word"));
            }
        }
        
        sql.append("        ORDER BY pay_order_time DESC ");
        sql.append("    ) t ");
        sql.append(") WHERE recNum BETWEEN ? AND ? ");
        
        // 계산된 페이징 값 추가
        params.add(startNum);
        params.add(endNum);
    
        return jdbcTemplate.query(sql.toString(), new BeanPropertyRowMapper<>(OrderDto.class), params.toArray());
    }

    // 2. 배송 상태 수정 (MyBatis updateDeliveryState 대응)
    public void updateDeliveryState(Map<String, Object> map) {
        String sql = "UPDATE t_shopping_order SET delivery_state = ? WHERE order_id = ?";
        jdbcTemplate.update(sql, map.get("delivery_state"), map.get("order_id"));
    }

    // 3. 주문 상세 조회 (MyBatis selectOrderDetail 대응)
    public OrderDto selectOrderDetail(int order_id) {
        String sql = "SELECT * FROM t_shopping_order WHERE order_id = ?";
        try {
            return jdbcTemplate.queryForObject(sql, new BeanPropertyRowMapper<>(OrderDto.class), order_id);
        } catch (Exception e) {
            return null; // 데이터 없을 시 null 반환
        }
    }

    // 4. 주문자 정보 조회 (MyBatis selectOrderer 대응)
    public MemberDto selectOrderer(String member_id) {
        String sql = "SELECT * FROM t_shopping_member WHERE member_id = ?";
        try {
            return jdbcTemplate.queryForObject(sql, new BeanPropertyRowMapper<>(MemberDto.class), member_id);
        } catch (Exception e) {
            return null;
        }
    }
}