package com.example.bookshop.controller;

import com.example.bookshop.service.AdminOrderService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.Calendar;
import java.util.HashMap;
import java.util.Map;

@Controller
@RequestMapping("/admin/order")
@RequiredArgsConstructor
public class AdminOrderController {

    private final AdminOrderService adminOrderService;

    @ModelAttribute("sideMenu")
    public String addSideMenu() {
        return "adminMode";
    }

    // 1. 주문 관리 메인 페이지 (AdminGoods 방식과 동일한 페이징/날짜 로직 적용)
    @RequestMapping(value = "/adminOrderMain", method = {RequestMethod.GET, RequestMethod.POST})
    public String adminOrderMain(@RequestParam(required = false) Map<String, Object> condMap, Model model) {
        
        Calendar cal = Calendar.getInstance();
        int endYear = cal.get(Calendar.YEAR);
        int endMonth = cal.get(Calendar.MONTH) + 1;
        int endDay = cal.get(Calendar.DAY_OF_MONTH);
        
        if (condMap == null) condMap = new HashMap<>();
        
        // 페이징 기본값 설정
        String section = (condMap.get("section") == null) ? "1" : condMap.get("section").toString();
        String pageNum = (condMap.get("pageNum") == null) ? "1" : condMap.get("pageNum").toString();
        
        // 날짜 기본값 설정 (상품 관리와 동일 패턴)
        if (condMap.get("beginYear") == null) {
            condMap.put("beginYear", String.valueOf(endYear - 1));
            condMap.put("beginMonth", String.valueOf(endMonth));
            condMap.put("beginDay", String.valueOf(endDay));
            condMap.put("endYear", String.valueOf(endYear));
            condMap.put("endMonth", String.valueOf(endMonth));
            condMap.put("endDay", String.valueOf(endDay));
        }
        
        condMap.put("section", section);
        condMap.put("pageNum", pageNum);
        
        // 서비스 호출
        Map<String, Object> resultMap = adminOrderService.listNewOrder(condMap);
        
        model.addAttribute("newOrderList", resultMap.get("newOrderList"));
        model.addAttribute("section", section);
        model.addAttribute("pageNum", pageNum);
        model.addAttribute("endYear", endYear);
        model.addAttribute("endMonth", endMonth);
        model.addAttribute("endDay", endDay);
        model.addAttribute("bodyView", "admin/order/adminOrderMain");
        
        return "common/layout";
    }

    // 2. 주문 상세 페이지
    @PostMapping("/orderDetail")
    public String orderDetail(@RequestParam int order_id, Model model) {
        model.addAttribute("orderMap", adminOrderService.orderDetail(order_id));
        model.addAttribute("bodyView", "admin/order/orderDetail");
        return "common/layout";
    }

    // 3. 배송 상태 수정 (AJAX)
    @PostMapping("/modifyDeliveryState")
    @ResponseBody
    public String modifyDeliveryState(@RequestParam Map<String, Object> paramMap) {
        try {
            adminOrderService.modifyDeliveryState(paramMap);
            return "mod_success";
        } catch (Exception e) {
            return "failed";
        }
    }
}