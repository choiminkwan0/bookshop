package com.example.bookshop.service;

import com.example.bookshop.dto.*;
import com.example.bookshop.repository.AdminGoodsRepository;
import com.example.bookshop.repository.AdminOrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service("adminGoodsService")
@Transactional(readOnly = true) // 기본적으로 읽기 전용으로 설정
@RequiredArgsConstructor
public class AdminGoodsService {

    private final AdminGoodsRepository adminGoodsRepository;
    private final AdminOrderRepository adminOrderRepository;

    // 1. 상품 등록
    @Transactional
    public int addNewGoods(Map<String, Object> newGoodsMap) {
        // 상품 기본 정보 저장 후 생성된 goods_id 반환
        int goods_id = adminGoodsRepository.insertNewGoods(newGoodsMap);
        
        // 이미지 리스트가 있다면 저장
        List<ImageFileDto> imageFileList = (List<ImageFileDto>) newGoodsMap.get("imageFileList");
        if (imageFileList != null && !imageFileList.isEmpty()) {
            for (ImageFileDto dto : imageFileList) {
                dto.setGoods_id(goods_id); // 등록된 상품 ID를 이미지에 세팅
            }
            adminGoodsRepository.insertGoodsImageFile(imageFileList);
        }
        return goods_id;
    }

    // 2. 상품 목록 조회
    public List<GoodsDto> listNewGoods(Map<String, Object> condMap) {
        return adminGoodsRepository.selectNewGoodsList(condMap);
    }

    // 3. 상품 상세 조회 (정보 + 이미지 리스트)
    public Map<String, Object> goodsDetail(int goods_id) {
        Map<String, Object> goodsMap = new HashMap<>();
        goodsMap.put("goods", adminGoodsRepository.selectGoodsDetail(goods_id));
        goodsMap.put("imageFileList", adminGoodsRepository.selectGoodsImageFileList(goods_id));
        return goodsMap;
    }

    // 4. 상품 정보 수정
    @Transactional
    public void modifyGoodsInfo(Map<String, Object> goodsMap) {
        adminGoodsRepository.updateGoodsInfo(goodsMap);
    }

    // 5. 상품 이미지 수정
    @Transactional
    public void modifyGoodsImage(List<ImageFileDto> imageFileList) {
        adminGoodsRepository.updateGoodsImage(imageFileList);
    }

    // 6. 상품 이미지 삭제
    @Transactional
    public void removeGoodsImage(List<ImageFileDto> fileList) {
        adminGoodsRepository.deleteGoodsImage(fileList);
    }

    // 7. 주문 목록 조회
    public List<OrderDto> listOrderGoods(Map<String, Object> condMap) {
        return adminOrderRepository.selectNewOrderList(condMap);
    }

    // 8. 주문 정보 수정 (배송 상태 등)
    @Transactional
    public void modifyOrderGoods(Map<String, Object> orderMap) {
        adminOrderRepository.updateDeliveryState(orderMap);
    }
    
    // 9. 주문 상세 조회
    public OrderDto orderDetail(int order_id) {
        return adminOrderRepository.selectOrderDetail(order_id);
    }
    
    // 10. 주문자 정보 조회
    public MemberDto ordererDetail(String member_id) {
        return adminOrderRepository.selectOrderer(member_id);
    }
}