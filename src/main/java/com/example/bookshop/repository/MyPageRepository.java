package com.example.bookshop.repository;

import com.example.bookshop.dto.MemberDto;
import com.example.bookshop.dto.OrderDto;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.BeanPropertyRowMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;
import java.util.StringJoiner;

@Repository
@RequiredArgsConstructor
public class MyPageRepository {

    private final JdbcTemplate jdbcTemplate;

    // 1. 주문 내역 목록 조회
    public List<OrderDto> selectMyOrderGoodsList(String member_id) {
        String sql = "SELECT * FROM t_shopping_order WHERE member_id = ? ORDER BY pay_order_time DESC";
        return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(OrderDto.class), member_id);
    }

    // 2. 개별 주문 상세 정보
    public List<OrderDto> selectMyOrderInfo(String order_id) {
        String sql = "SELECT * FROM t_shopping_order WHERE order_id = ?";
        return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(OrderDto.class), new Object[]{order_id});
    }

    // 3. 기간별 주문 조회
    public List<OrderDto> selectMyOrderHistoryList(Map<String, Object> dateMap) {
        String sql = "SELECT * FROM t_shopping_order WHERE member_id = ? AND to_char(pay_order_time, 'yyyy-mm-dd') BETWEEN ? AND ? ORDER BY pay_order_time DESC";
        return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(OrderDto.class), 
                dateMap.get("member_id"), dateMap.get("beginDate"), dateMap.get("endDate"));
    }

    // 4. 회원 정보 수정 (동적 업데이트)
    public void updateMyInfo(Map<String, Object> paramMap) {
        StringJoiner setClause = new StringJoiner(", ");
        // 필수 값 member_id 제외하고 동적으로 세팅
        paramMap.forEach((key, value) -> {
            if (!key.equals("member_id") && value != null && !value.toString().isEmpty()) {
                setClause.add(key + " = ?");
            }
        });

        String sql = "UPDATE t_shopping_member SET " + setClause.toString() + " WHERE member_id = ?";
        
        List<Object> values = paramMap.entrySet().stream()
                .filter(e -> !e.getKey().equals("member_id") && e.getValue() != null && !e.getValue().toString().isEmpty())
                .map(Map.Entry::getValue)
                .collect(java.util.stream.Collectors.toList());
        values.add(paramMap.get("member_id"));
        
        jdbcTemplate.update(sql, values.toArray());
    }

    // 5. 내 정보 상세 조회
    public MemberDto selectMyDetailInfo(String member_id) {
        String sql = "SELECT * FROM t_shopping_member WHERE member_id = ?";
        return jdbcTemplate.queryForObject(sql, new BeanPropertyRowMapper<>(MemberDto.class), member_id);
    }

    // 6. 주문 취소
    public void updateMyOrderCancel(String order_id) {
        jdbcTemplate.update("UPDATE t_shopping_order SET delivery_state = 'cancel_order' WHERE order_id = ?", order_id);
    }
}