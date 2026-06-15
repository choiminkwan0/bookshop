package com.example.bookshop.controller;

import java.util.List;
import java.util.ArrayList;
import com.example.bookshop.dto.OrderDto;
import com.example.bookshop.dto.MemberDto;
import com.example.bookshop.service.MyPageService;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Map;

@Controller
@RequestMapping("/mypage")
@RequiredArgsConstructor
public class MyPageController {

    private final MyPageService myPageService;

    // 모든 요청 시 사이드 메뉴 상태를 "myPage"로 설정
    @ModelAttribute("sideMenu")
    public String addSideMenu() {
        return "myPage";
    }

    @GetMapping("/myPageMain")
    public String myPageMain(HttpSession session, Model model) {
        MemberDto member = (MemberDto) session.getAttribute("memberInfo");
        if (member == null) return "redirect:/member/loginForm";
        
        model.addAttribute("myOrderList", myPageService.listMyOrderGoods(member.getMember_id()));
        model.addAttribute("bodyView", "mypage/myPageMain");
        return "common/layout";
    }

    // 1. 내 주문 목록 조회 - 레이아웃 적용
    @GetMapping("/listMyOrderGoods")
    public String listMyOrderGoods(HttpSession session, Model model) {
        MemberDto member = (MemberDto) session.getAttribute("memberInfo");
        if (member == null) return "redirect:/member/loginForm";
        
        model.addAttribute("myOrderList", myPageService.listMyOrderGoods(member.getMember_id()));
        model.addAttribute("bodyView", "mypage/listMyOrderHistory");
        return "common/layout";
    }

    // 2. 주문 상세 조회 - 레이아웃 적용
    @GetMapping("/findMyOrderInfo")
    public String findMyOrderInfo(@RequestParam int order_id, HttpSession session, Model model) {
        List<OrderDto> orderList = myPageService.findMyOrderInfo(order_id);
    
        if (orderList == null) {
            orderList = new ArrayList<>();
        }
    
        model.addAttribute("myOrderList", orderList);
    
        MemberDto member = (MemberDto) session.getAttribute("memberInfo");
        model.addAttribute("orderer", member);
    
        model.addAttribute("bodyView", "mypage/myOrderDetail");
        return "common/layout";
    }

    // 3. 기간별 주문 내역 조회 - 레이아웃 적용
    @GetMapping("/listMyOrderHistory")
    public String listMyOrderHistory(
        @RequestParam(required = false) String fixedSearchPeriod,
        @RequestParam(required = false) String beginDate,
        @RequestParam(required = false) String endDate,
        HttpSession session, Model model) {

        MemberDto member = (MemberDto) session.getAttribute("memberInfo");
        if (member == null) return "redirect:/member/loginForm";

        model.addAttribute("orderHistory", 
            myPageService.listMyOrderHistory(member.getMember_id(), fixedSearchPeriod, beginDate, endDate));
    
        model.addAttribute("bodyView", "mypage/listMyOrderHistory");
        return "common/layout";
    }

    // 4. 내 정보 수정 - 리다이렉트이므로 레이아웃 제외
    @PostMapping("/modifyMyInfo")
    public String modifyMyInfo(@RequestParam Map<String, Object> paramMap, HttpSession session) {
        MemberDto member = (MemberDto) session.getAttribute("memberInfo");
        paramMap.put("member_id", member.getMember_id()); 
        
        MemberDto updatedMember = myPageService.modifyMyInfo(paramMap);
        session.setAttribute("memberInfo", updatedMember);
        return "redirect:/mypage/myDetailInfo";
    }

    // 5. 주문 취소
    @PostMapping("/cancelOrder")
    public String cancelOrder(@RequestParam int order_id, RedirectAttributes rttr) {
        myPageService.cancelOrder(order_id);
        rttr.addFlashAttribute("message", "cancel_order");
        return "redirect:/mypage/myPageMain";
    }

    // 6. 내 정보 상세 조회 - 레이아웃 적용
    @GetMapping("/myDetailInfo")
    public String myDetailInfo(HttpSession session, Model model) {
        MemberDto member = (MemberDto) session.getAttribute("memberInfo");
        if (member == null) return "redirect:/member/loginForm";
        
        model.addAttribute("memberInfo", myPageService.myDetailInfo(member.getMember_id()));
        model.addAttribute("bodyView", "mypage/myDetailInfo");
        return "common/layout";
    }
}