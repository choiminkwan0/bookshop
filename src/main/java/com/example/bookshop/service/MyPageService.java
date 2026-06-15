package com.example.bookshop.service;

import com.example.bookshop.dto.MemberDto;
import com.example.bookshop.dto.OrderDto;
import com.example.bookshop.repository.MyPageRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MyPageService {

    private final MyPageRepository myPageRepository;

    // 1. 내 주문 목록 조회
    public List<OrderDto> listMyOrderGoods(String member_id) {
        return myPageRepository.selectMyOrderGoodsList(member_id);
    }

    // 2. 주문 상세 조회 (int를 String으로 변환하여 전달)
    public List<OrderDto> findMyOrderInfo(int order_id) {
        return myPageRepository.selectMyOrderInfo(String.valueOf(order_id));
    }

    // 3. 기간별 주문 내역 조회 (Map으로 묶어서 전달)
    public List<OrderDto> listMyOrderHistory(String member_id, String fixedSearchPeriod, String beginDate, String endDate) {
        Map<String, Object> dateMap = new HashMap<>();
        dateMap.put("member_id", member_id);
        dateMap.put("fixedSearchPeriod", fixedSearchPeriod); // 추가
        dateMap.put("beginDate", beginDate);
        dateMap.put("endDate", endDate);
        
        return myPageRepository.selectMyOrderHistoryList(dateMap);
    }

    // 4. 내 정보 수정
    @Transactional
    public MemberDto modifyMyInfo(Map<String, Object> memberMap) {
        myPageRepository.updateMyInfo(memberMap);
        return myPageRepository.selectMyDetailInfo((String) memberMap.get("member_id"));
    }

    // 5. 주문 취소
    @Transactional
    public void cancelOrder(int order_id) {
        myPageRepository.updateMyOrderCancel(String.valueOf(order_id));
    }

    // 6. 내 정보 상세 조회
    public MemberDto myDetailInfo(String member_id) {
        return myPageRepository.selectMyDetailInfo(member_id);
    }
}