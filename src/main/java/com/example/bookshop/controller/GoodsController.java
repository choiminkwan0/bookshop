package com.example.bookshop.controller;

import com.example.bookshop.dto.GoodsDto;
import com.example.bookshop.service.GoodsService;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/goods")
@RequiredArgsConstructor
public class GoodsController {

    private final GoodsService goodsService;

    // 1. 상품 상세 정보 조회
    @GetMapping("/detail")
    public String goodsDetail(@RequestParam String goods_id, HttpSession session, Model model) {
        Map<String, Object> goodsMap = goodsService.goodsDetail(goods_id);
        model.addAttribute("goodsMap", goodsMap);
        
        // 최근 본 상품 추가 로직
        addGoodsInQuick(goods_id, (GoodsDto) goodsMap.get("goods"), session);
        
        // 레이아웃 적용
        model.addAttribute("bodyView", "goods/goodsDetail");
        return "common/layout";
    }

    // 2. 키워드 검색 (자동 완성용 - 데이터 반환이므로 레이아웃 제외)
    @GetMapping(value = "/keywordSearch", produces = "application/json; charset=utf8")
    @ResponseBody
    public List<String> keywordSearch(@RequestParam String keyword) {
        return goodsService.keywordSearch(keyword);
    }

    // 3. 검색어 기준 상품 조회
    @GetMapping("/searchGoods")
    public String searchGoods(@RequestParam String searchWord, Model model) {
        model.addAttribute("goodsList", goodsService.searchGoods(searchWord));
        
        // 레이아웃 적용
        model.addAttribute("bodyView", "goods/searchGoods");
        return "common/layout";
    }

    // 4. 상품 목록 조회
    @GetMapping("/list")
    public String listGoods(@RequestParam(required = false, defaultValue = "컴퓨터와 인터넷") String sort, Model model) {
        model.addAttribute("goodsList", goodsService.listGoodsBySort(sort));
        
        // 레이아웃 적용
        model.addAttribute("bodyView", "goods/searchGoods");
        return "common/layout";
    }

    // 최근 본 상품 관리 (수정된 로직)
    private void addGoodsInQuick(String goods_id, GoodsDto goodsDto, HttpSession session) {
        List<GoodsDto> quickGoodsList = (List<GoodsDto>) session.getAttribute("quickGoodsList");
        if (quickGoodsList == null) {
            quickGoodsList = new ArrayList<>();
        }
    
        int idToCompare = Integer.parseInt(goods_id);
    
        boolean alreadyExisted = quickGoodsList.stream()
                .anyMatch(g -> g.getGoods_id() == idToCompare);
    
        if (!alreadyExisted) {
            if (quickGoodsList.size() >= 4) {
                quickGoodsList.remove(0);
            }
            quickGoodsList.add(goodsDto);
        }
        session.setAttribute("quickGoodsList", quickGoodsList);
        session.setAttribute("quickGoodsListNum", quickGoodsList.size());
    }
}