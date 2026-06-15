package com.example.bookshop.service;

import com.example.bookshop.dto.OrderDto;
import com.example.bookshop.repository.AdminOrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service("adminOrderService")
@Transactional(readOnly = true)
@RequiredArgsConstructor
public class AdminOrderService {

    private final AdminOrderRepository adminOrderRepository;

    // 1. 주문 목록 조회 (날짜 자동 계산 로직 포함)
    public Map<String, Object> listNewOrder(Map<String, Object> paramMap) {
        // 날짜/페이징 기본값 설정
        String today = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd"));
        paramMap.putIfAbsent("beginDate", today);
        paramMap.putIfAbsent("endDate", today);
        paramMap.putIfAbsent("section", "1");
        paramMap.putIfAbsent("pageNum", "1");

        // 리스트 조회
        List<OrderDto> newOrderList = adminOrderRepository.selectNewOrderList(paramMap);

        // 결과 Map 생성
        Map<String, Object> resultMap = new HashMap<>();
        resultMap.put("newOrderList", newOrderList);
        resultMap.put("section", paramMap.get("section"));
        resultMap.put("pageNum", paramMap.get("pageNum"));
        
        return resultMap;
    }

    // 2. 주문 상세 조회 (주문 정보 + 주문자 정보)
    public Map<String, Object> orderDetail(int order_id) {
        Map<String, Object> orderMap = new HashMap<>();
        OrderDto orderInfo = adminOrderRepository.selectOrderDetail(order_id);
        
        orderMap.put("orderInfo", orderInfo);
        
        if (orderInfo != null) {
            // 주문자가 존재하는 경우 회원 정보도 함께 조회
            orderMap.put("memberInfo", adminOrderRepository.selectOrderer(orderInfo.getMember_id()));
        }
        
        return orderMap;
    }

    // 3. 배송 상태 수정
    @Transactional
    public void modifyDeliveryState(Map<String, Object> paramMap) {
        adminOrderRepository.updateDeliveryState(paramMap);
    }
}