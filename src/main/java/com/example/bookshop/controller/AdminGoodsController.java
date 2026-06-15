package com.example.bookshop.controller;

import com.example.bookshop.dto.*;
import com.example.bookshop.service.AdminGoodsService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/admin/goods")
@RequiredArgsConstructor
public class AdminGoodsController {

    private final AdminGoodsService adminGoodsService;

    // 모든 요청 시 사이드 메뉴 상태를 "adminMode"로 설정
    @ModelAttribute("sideMenu")
    public String addSideMenu() {
        return "adminMode";
    }

    // 1. 상품 관리 메인 페이지 (목록)
    @GetMapping("/adminGoodsMain")
    public String adminGoodsMain(@RequestParam(required = false) Map<String, Object> condMap, Model model) {
        
        java.util.Calendar cal = java.util.Calendar.getInstance();
        int endYear = cal.get(java.util.Calendar.YEAR);
        int endMonth = cal.get(java.util.Calendar.MONTH) + 1;
        int endDay = cal.get(java.util.Calendar.DAY_OF_MONTH);
        
        String section = (condMap.get("section") == null) ? "1" : condMap.get("section").toString();
        String pageNum = (condMap.get("pageNum") == null) ? "1" : condMap.get("pageNum").toString();
        
        model.addAttribute("endYear", endYear);
        model.addAttribute("endMonth", endMonth);
        model.addAttribute("endDay", endDay);
        model.addAttribute("section", section);
        model.addAttribute("pageNum", pageNum);
        
        if (condMap == null) condMap = new HashMap<>();
        if (condMap.get("beginYear") == null) {
            condMap.put("beginYear", String.valueOf(endYear - 1));
            condMap.put("beginMonth", String.valueOf(endMonth));
            condMap.put("beginDay", String.valueOf(endDay));
            condMap.put("endYear", String.valueOf(endYear));
            condMap.put("endMonth", String.valueOf(endMonth));
            condMap.put("endDay", String.valueOf(endDay));
            condMap.put("section", section);
            condMap.put("pageNum", pageNum);
        }

        List<GoodsDto> goodsList = adminGoodsService.listNewGoods(condMap);
        model.addAttribute("goodsList", goodsList);
        model.addAttribute("bodyView", "admin/goods/adminGoodsMain");
        return "common/layout";
    }

    // 2. 상품 등록 페이지
    @GetMapping("/addNewGoodsForm")
    public String addNewGoodsForm(Model model) {
        model.addAttribute("bodyView", "admin/goods/addNewGoodsForm");
        return "common/layout";
    }

    // 3. 상품 등록 처리
    @PostMapping("/addNewGoods")
    public String addNewGoods(@RequestParam Map<String, Object> newGoodsMap) {
        adminGoodsService.addNewGoods(newGoodsMap);
        return "redirect:/admin/goods/adminGoodsMain";
    }

    // 4. 상품 상세 조회 및 수정 페이지
    @GetMapping("/modifyGoodsForm")
    public String modifyGoodsForm(@RequestParam("goods_id") int goods_id, Model model) {
        Map<String, Object> goodsMap = adminGoodsService.goodsDetail(goods_id);
        model.addAttribute("goodsMap", goodsMap);
        model.addAttribute("bodyView", "admin/goods/modifyGoodsForm");
        return "common/layout";
    }

    // 5. 상품 정보 수정 처리
    @PostMapping("/modifyGoodsInfo")
    public String modifyGoodsInfo(@RequestParam Map<String, Object> goodsMap) {
        adminGoodsService.modifyGoodsInfo(goodsMap);
        return "redirect:/admin/goods/modifyGoodsForm?goods_id=" + goodsMap.get("goods_id");
    }

    // 6. 주문 관리 목록
    @GetMapping("/adminOrderMain")
    public String adminOrderMain(@RequestParam(required = false) Map<String, Object> condMap, Model model) {
        // 날짜/페이징 기본값 처리
        java.util.Calendar cal = java.util.Calendar.getInstance();
        int endYear = cal.get(java.util.Calendar.YEAR);
        int endMonth = cal.get(java.util.Calendar.MONTH) + 1;
        int endDay = cal.get(java.util.Calendar.DAY_OF_MONTH);
        
        if (condMap == null) condMap = new HashMap<>();
        if (condMap.get("beginDate") == null) {
            condMap.put("beginDate", (endYear - 1) + "-" + endMonth + "-" + endDay);
            condMap.put("endDate", endYear + "-" + endMonth + "-" + endDay);
        }
        
        List<OrderDto> orderList = adminGoodsService.listOrderGoods(condMap);
        model.addAttribute("newOrderList", orderList);
        model.addAttribute("bodyView", "admin/goods/adminOrderMain");
        return "common/layout";
    }

    // 7. 주문 정보 수정 처리
    @PostMapping("/modifyDeliveryState")
    @ResponseBody
    public String modifyDeliveryState(@RequestParam Map<String, Object> orderMap) {
        try {
            adminGoodsService.modifyOrderGoods(orderMap);
            return "mod_success";
        } catch (Exception e) {
            return "failed";
        }
    }
}