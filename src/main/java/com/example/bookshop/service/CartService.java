package com.example.bookshop.service;

import com.example.bookshop.dto.CartDto;
import com.example.bookshop.dto.GoodsDto;
import com.example.bookshop.repository.CartRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CartService {

    private final CartRepository cartRepository;

    // 1. 장바구니 목록 및 상품 상세 정보 조회
    public Map<String, Object> myCartList(String member_id) {
        List<CartDto> myCartList = cartRepository.selectCartList(member_id);
        List<GoodsDto> myGoodsList = cartRepository.selectGoodsList(myCartList);

        Map<String, Object> cartMap = new HashMap<>();
        cartMap.put("myCartList", myCartList);
        cartMap.put("myGoodsList", myGoodsList);
        return cartMap;
    }

    // 2. 장바구니에 상품 존재 여부 확인
    public boolean findCartGoods(int goods_id, String member_id) {
        CartDto cartDto = new CartDto();
        cartDto.setGoods_id(goods_id);
        cartDto.setMember_id(member_id);
        
        String result = cartRepository.selectCountInCart(cartDto);
        return "true".equals(result); // "true" 문자열과 비교하여 boolean 반환
    }

    // 3. 장바구니 추가
    @Transactional
    public void addGoodsInCart(CartDto cartDto) {
        // ID 생성 로직 (시퀀스 또는 MaxId 계산)
        int cart_id = cartRepository.selectMaxCartId();
        cartDto.setCart_id(cart_id);
        
        // 수량이 설정되지 않았다면 기본값 1 적용
        if (cartDto.getCart_goods_qty() == 0) {
            cartDto.setCart_goods_qty(1);
        }
        
        cartRepository.insertGoodsInCart(cartDto);
    }

    // 4. 장바구니 수량 수정 (원본 로직: 성공 여부를 boolean으로 리턴)
    @Transactional
    public boolean modifyCartQty(CartDto cartDto) {
        int result = cartRepository.updateCartGoodsQty(cartDto);
        return result > 0; // 수정된 행의 개수가 0보다 크면 true
    }

    // 5. 장바구니 상품 삭제
    @Transactional
    public void removeCartGoods(int cart_id) {
        cartRepository.deleteCartGoods(cart_id);
    }
}