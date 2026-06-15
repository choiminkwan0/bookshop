package com.example.bookshop.controller;

import com.example.bookshop.dto.CartDto;
import com.example.bookshop.dto.MemberDto;
import com.example.bookshop.service.CartService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.ModelAndView;

import java.util.Map;

@Controller
@RequestMapping("/cart")
@RequiredArgsConstructor
public class CartController {

    private final CartService cartService;

    // 1. 장바구니 목록 조회 - 레이아웃 적용
    @GetMapping("/myCartList")
    public ModelAndView myCartList(HttpServletRequest request, HttpServletResponse response) throws Exception {
    ModelAndView mav = new ModelAndView("common/layout");
    HttpSession session = request.getSession();
    
    MemberDto memberInfo = (MemberDto) session.getAttribute("memberInfo");
    
    // 1. 비로그인 상태일 때의 처리
    if (memberInfo == null) {
        return new ModelAndView("redirect:/member/loginForm");     
    }
    
    // 2. 로그인 상태일 때만 아래 로직 실행
    mav.addObject("bodyView", "cart/myCartList");
    
    String member_id = memberInfo.getMember_id();
    Map<String, Object> cartMap = cartService.myCartList(member_id);
    session.setAttribute("cartMap", cartMap);
    
    return mav;
}

    // 2. 장바구니 상품 추가 - 데이터 처리(AJAX)이므로 레이아웃 제외
    @PostMapping(value = "/add", produces = "application/text; charset=utf8")
    @ResponseBody
    public String addGoodsInCart(@RequestParam("goods_id") int goods_id, 
                                 @RequestParam("cart_goods_qty") int cart_goods_qty, 
                                 HttpSession session) throws Exception {
        
        MemberDto memberInfo = (MemberDto) session.getAttribute("memberInfo");
        String member_id = memberInfo.getMember_id();
        
        if (cartService.findCartGoods(goods_id, member_id)) {
            return "already_existed";
        }
        
        CartDto cartDto = new CartDto();
        cartDto.setMember_id(member_id);
        cartDto.setGoods_id(goods_id);
        cartDto.setCart_goods_qty(cart_goods_qty);
        
        cartService.addGoodsInCart(cartDto);
        
        return "add_success";
    }

    // 3. 장바구니 수량 수정 - 데이터 처리(AJAX)이므로 레이아웃 제외
    @PostMapping("/modifyCartQty")
    @ResponseBody
    public String modifyCartQty(@RequestParam("cart_id") int cart_id, 
                                @RequestParam("qty") int qty, // JSP에서 보낸 이름과 일치
                                HttpSession session) throws Exception {
    
    MemberDto memberInfo = (MemberDto) session.getAttribute("memberInfo");
    
    CartDto cartDto = new CartDto();
    cartDto.setMember_id(memberInfo.getMember_id());
    cartDto.setCart_id(cart_id);        // cart_id 설정
    cartDto.setCart_goods_qty(qty);
        
        boolean result = cartService.modifyCartQty(cartDto);
        
        return result ? "modify_success" : "modify_failed";
    }

    // 4. 장바구니 상품 삭제 - 리다이렉트이므로 레이아웃 제외
    @PostMapping("/removeCartGoods")
    public ModelAndView removeCartGoods(@RequestParam("cart_id") int cart_id,
                                        HttpServletRequest request, HttpServletResponse response) throws Exception {
        
        cartService.removeCartGoods(cart_id);
        
        ModelAndView mav = new ModelAndView("redirect:/cart/myCartList");
        return mav;
    }
}