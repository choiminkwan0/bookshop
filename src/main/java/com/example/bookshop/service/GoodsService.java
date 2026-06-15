package com.example.bookshop.service;

import com.example.bookshop.dto.GoodsDto;
import com.example.bookshop.dto.ImageFileDto;
import com.example.bookshop.repository.GoodsRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class GoodsService {

    private final GoodsRepository goodsRepository;

    // 1. 상품 목록 조회 (상태별로 레포지토리 호출)
    public Map<String, List<GoodsDto>> listGoods() {
        Map<String, List<GoodsDto>> goodsMap = new HashMap<>();
        goodsMap.put("bestseller", goodsRepository.selectGoodsList("bestseller"));
        goodsMap.put("newbook", goodsRepository.selectGoodsList("newbook"));
        goodsMap.put("steadybook", goodsRepository.selectGoodsList("steadybook"));
        return goodsMap;
    }

    // 2. 상품 상세 정보 (String 타입으로 변경)
    public Map<String, Object> goodsDetail(String goods_id) {
        Map<String, Object> goodsMap = new HashMap<>();
        // 레포지토리 메서드와 매핑
        GoodsDto goodsDto = goodsRepository.selectGoodsDetail(goods_id);
        List<ImageFileDto> imageList = goodsRepository.selectGoodsDetailImage(goods_id);
        
        goodsMap.put("goods", goodsDto);
        goodsMap.put("imageList", imageList);
        return goodsMap;
    }

    // 3. 키워드 검색
    public List<String> keywordSearch(String keyword) {
        return goodsRepository.selectKeywordSearch(keyword);
    }

    // 4. 검색어 기준 상품 조회
    public List<GoodsDto> searchGoods(String searchWord) {
        return goodsRepository.selectGoodsBySearchWord(searchWord);
    }
    
    public List<GoodsDto> listGoodsBySort(String goodsSort) {
        return goodsRepository.selectGoodsBySort(goodsSort);
    }
}