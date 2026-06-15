package com.example.bookshop.service;

import com.example.bookshop.dto.OrderDto;
import com.example.bookshop.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class OrderService {

    private final OrderRepository orderRepository;

    // 1. 내 주문 상품 목록 조회 (레포지토리의 selectMyOrderList와 연결)
    public List<OrderDto> listMyOrderGoods(OrderDto orderDto) {
        return orderRepository.selectMyOrderList(orderDto);
    }

    // 2. 신규 주문 처리
    @Transactional
    public void addNewOrder(OrderDto orderDto) {
        // 주문 ID 및 시퀀스 처리 등 비즈니스 로직 수행
        orderRepository.insertNewOrder(orderDto);
        
        // 장바구니에서 상품 삭제 (String 변환 처리)
        orderRepository.deleteGoodsFromCart(String.valueOf(orderDto.getGoods_id()));
    }

    @Transactional
    public void addNewOrder(List<OrderDto> orderList) {
        for (OrderDto orderDto : orderList) {
            orderRepository.insertNewOrder(orderDto);
            orderRepository.deleteGoodsFromCart(String.valueOf(orderDto.getGoods_id()));
        }
    }

    // 3. 주문 상세 조회 (int를 String으로 변환)
    public List<OrderDto> findMyOrder(int order_id) {
        return orderRepository.selectMyOrder(String.valueOf(order_id));
    }
}