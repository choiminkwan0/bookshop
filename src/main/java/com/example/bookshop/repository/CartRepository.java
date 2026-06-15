package com.example.bookshop.repository;

import com.example.bookshop.dto.CartDto;
import com.example.bookshop.dto.GoodsDto;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.BeanPropertyRowMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Collections;
import java.util.List;
import java.util.stream.Collectors;

@Repository
@RequiredArgsConstructor
public class CartRepository {

    private final JdbcTemplate jdbcTemplate;

    // 1. 카트 목록 조회
    public List<CartDto> selectCartList(String member_id) {
        String sql = "SELECT cart_id, goods_id, member_id, cart_goods_qty, creDate FROM t_shopping_cart WHERE member_id = ?";
        return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(CartDto.class), member_id);
    }

    // 2. 카트 내 상품 정보 조회 (IN 절 활용)
    public List<GoodsDto> selectGoodsList(List<CartDto> cartList) {
        if (cartList == null || cartList.isEmpty()) return Collections.emptyList();

        List<Integer> goodsIds = cartList.stream().map(CartDto::getGoods_id).collect(Collectors.toList());
        
        String placeholders = String.join(",", Collections.nCopies(goodsIds.size(), "?"));
        String sql = "SELECT g.*, d.fileName FROM t_shopping_goods g, t_goods_detail_image d " +
                     "WHERE g.goods_id = d.goods_id AND d.filetype = 'main_image' AND g.goods_id IN (" + placeholders + ") " +
                     "ORDER BY g.goods_creDate DESC";

        return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(GoodsDto.class), goodsIds.toArray());
    }

    // 3. 장바구니 상품 유무 확인
    public String selectCountInCart(CartDto cartDto) {
        // Oracle 기준: DECODE 사용 (MySQL 사용 시 IF 문으로 변경 필요)
        String sql = "SELECT decode(count(*), 0, 'false', 'true') FROM t_shopping_cart WHERE goods_id = ? AND member_id = ?";
        return jdbcTemplate.queryForObject(sql, String.class, cartDto.getGoods_id(), cartDto.getMember_id());
    }

    // 4. 장바구니 추가
    public void insertGoodsInCart(CartDto cartDto) {
        String sql = "INSERT INTO t_shopping_cart(cart_id, goods_id, member_id, cart_goods_qty) VALUES(?, ?, ?, ?)";
        jdbcTemplate.update(sql, cartDto.getCart_id(), cartDto.getGoods_id(), cartDto.getMember_id(), cartDto.getCart_goods_qty());
    }

    // 5. 수량 수정 (결과값을 반환하도록 수정)
    public int updateCartGoodsQty(CartDto cartDto) {
        String sql = "UPDATE t_shopping_cart SET cart_goods_qty = ? WHERE member_id = ? AND goods_id = ?";
        return jdbcTemplate.update(sql, cartDto.getCart_goods_qty(), cartDto.getMember_id(), cartDto.getGoods_id());
    }

    // 6. 삭제
    public void deleteCartGoods(int cart_id) {
        jdbcTemplate.update("DELETE FROM t_shopping_cart WHERE cart_id = ?", cart_id);
    }

    // 7. Max ID 조회
    public int selectMaxCartId() {
        return jdbcTemplate.queryForObject("SELECT nvl(max(cart_id), 0) + 1 FROM t_shopping_cart", Integer.class);
    }
}