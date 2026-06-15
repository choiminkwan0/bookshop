package com.example.bookshop.repository;

import com.example.bookshop.dto.OrderDto;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.BeanPropertyRowMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.BeanPropertySqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
@RequiredArgsConstructor
public class OrderRepository {

    private final JdbcTemplate jdbcTemplate;
    private final NamedParameterJdbcTemplate namedParameterJdbcTemplate;

    // 1. 오늘 주문 목록 조회
    public List<OrderDto> selectMyOrderList(OrderDto orderDto) {
        String sql = "SELECT * FROM t_shopping_order WHERE to_char(pay_order_time, 'yyyy-mm-dd') = to_char(sysdate, 'yyyy-mm-dd') " +
                     "AND member_id = ? ORDER BY pay_order_time DESC";
        return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(OrderDto.class), orderDto.getMember_id());
    }

    // 2. 주문 번호(seq) 생성
    public int getNewOrderSeq() {
        return jdbcTemplate.queryForObject("SELECT order_seq_num.nextval FROM dual", Integer.class);
    }

    // 3. 주문 ID 생성
    public int getNewOrderID() {
        return jdbcTemplate.queryForObject("SELECT seq_order_id.nextval FROM dual", Integer.class);
    }

    // 4. 주문 정보 입력
    public void insertNewOrder(OrderDto orderDto) {
        // order_seq_num은 별도로 설정해서 DTO에 담아 호출하거나 여기서 처리
        orderDto.setOrder_seq_num(getNewOrderSeq());
        
        String sql = "INSERT INTO t_shopping_order (order_seq_num, order_id, member_id, goods_id, goods_title, goods_fileName, " +
                     "order_goods_qty, goods_sales_price, orderer_name, receiver_name, receiver_hp1, receiver_hp2, receiver_hp3, " +
                     "receiver_tel1, receiver_tel2, receiver_tel3, delivery_address, delivery_message, delivery_method, " +
                     "gift_wrapping, pay_method, card_com_name, card_pay_month, orderer_hp, pay_orderer_hp_num) " +
                     "VALUES (:order_seq_num, :order_id, :member_id, :goods_id, :goods_title, :goods_fileName, " +
                     ":order_goods_qty, :goods_sales_price, :orderer_name, :receiver_name, :receiver_hp1, :receiver_hp2, :receiver_hp3, " +
                     ":receiver_tel1, :receiver_tel2, :receiver_tel3, :delivery_address, :delivery_message, :delivery_method, " +
                     ":gift_wrapping, :pay_method, :card_com_name, :card_pay_month, :orderer_hp, :pay_orderer_hp_num)";
        
        namedParameterJdbcTemplate.update(sql, new BeanPropertySqlParameterSource(orderDto));
    }

    // 5. 주문 상세 조회
    public List<OrderDto> selectMyOrder(String order_id) {
        String sql = "SELECT * FROM t_shopping_order WHERE to_char(pay_order_time, 'yyyy-mm-dd') = to_char(sysdate, 'yyyy-mm-dd') " +
                     "AND order_id = ? ORDER BY pay_order_time DESC";
        return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(OrderDto.class), order_id);
    }

    // 6. 장바구니 상품 삭제
    public void deleteGoodsFromCart(String goods_id) {
        jdbcTemplate.update("DELETE FROM t_shopping_cart WHERE goods_id = ?", goods_id);
    }
}