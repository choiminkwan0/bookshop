package com.example.bookshop.controller;

import com.example.bookshop.dto.MemberDto;
import com.example.bookshop.dto.OrderDto;
import com.example.bookshop.service.OrderService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.ModelAndView;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/order")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;

    // 1. 단일 상품 주문
    @PostMapping("/orderEachGoods.do")
    public ModelAndView orderEachGoods(@ModelAttribute("orderDto") OrderDto _orderDto, 
                                     HttpServletRequest request, HttpServletResponse response) throws Exception {
        
        request.setCharacterEncoding("utf-8");
        HttpSession session = request.getSession();
        
        Boolean isLogOn = (Boolean) session.getAttribute("isLogOn");
        String action = (String) session.getAttribute("action");

        if (isLogOn == null || !isLogOn) {
            session.setAttribute("orderInfo", _orderDto);
            session.setAttribute("action", "/order/orderEachGoods.do");
            return new ModelAndView("redirect:/member/loginForm.do");
        } else {
            if (action != null && action.equals("/order/orderEachGoods.do")) {
                _orderDto = (OrderDto) session.getAttribute("orderInfo");
                session.removeAttribute("action");
            }
        }

        // [수정] 레이아웃 호출 설정
        ModelAndView mav = new ModelAndView("common/layout");
        mav.addObject("bodyView", "order/orderGoodsForm"); // 실제 JSP 경로
        
        List<OrderDto> myOrderList = new ArrayList<>();
        myOrderList.add(_orderDto);

        MemberDto memberInfo = (MemberDto) session.getAttribute("memberInfo");
        
        session.setAttribute("myOrderList", myOrderList);
        session.setAttribute("orderer", memberInfo);
        
        return mav;
    }

    // 2. 장바구니 전체 주문
    @PostMapping("/orderAllCartGoods.do")
    public ModelAndView orderAllCartGoods(@RequestParam("cart_goods_qty") String[] cart_goods_qty,
                                        HttpServletRequest request, HttpServletResponse response) throws Exception {
        
        // [수정] 레이아웃 호출 설정
        ModelAndView mav = new ModelAndView("common/layout");
        mav.addObject("bodyView", "order/orderAllCartGoods"); // 실제 JSP 경로
        
        HttpSession session = request.getSession();
        
        Map<String, Object> cartMap = (Map<String, Object>) session.getAttribute("cartMap");
        List<OrderDto> myOrderList = new ArrayList<>();
        List<OrderDto> myGoodsList = (List<OrderDto>) cartMap.get("myGoodsList");
        MemberDto memberVO = (MemberDto) session.getAttribute("memberInfo");

        for (String qtyInfo : cart_goods_qty) {
            String[] cart_goods = qtyInfo.split(":");
            for (OrderDto goodsDto : myGoodsList) {
                if (goodsDto.getGoods_id() == Integer.parseInt(cart_goods[0])) {
                    OrderDto _orderDto = new OrderDto();
                    _orderDto.setGoods_id(goodsDto.getGoods_id());
                    _orderDto.setGoods_title(goodsDto.getGoods_title());
                    _orderDto.setGoods_sales_price(goodsDto.getGoods_sales_price());
                    _orderDto.setGoods_fileName(goodsDto.getGoods_fileName());
                    _orderDto.setOrder_goods_qty(Integer.parseInt(cart_goods[1]));
                    myOrderList.add(_orderDto);
                    break;
                }
            }
        }
        session.setAttribute("myOrderList", myOrderList);
        session.setAttribute("orderer", memberVO);
        return mav;
    }

    // 3. 결제 처리
    @PostMapping("/payToOrderGoods.do")
    public ModelAndView payToOrderGoods(@RequestParam Map<String, String> receiverMap,
                                      HttpServletRequest request, HttpServletResponse response) throws Exception {
        
        // [수정] 레이아웃 호출 설정
        ModelAndView mav = new ModelAndView("common/layout");
        mav.addObject("bodyView", "order/payToOrderGoods"); // 실제 JSP 경로
        
        HttpSession session = request.getSession();
        MemberDto memberVO = (MemberDto) session.getAttribute("orderer");
        String orderer_hp = memberVO.getHp1() + "-" + memberVO.getHp2() + "-" + memberVO.getHp3();
        List<OrderDto> myOrderList = (List<OrderDto>) session.getAttribute("myOrderList");

        for (OrderDto orderDto : myOrderList) {
            orderDto.setMember_id(memberVO.getMember_id());
            orderDto.setOrderer_name(memberVO.getMember_name());
            orderDto.setReceiver_name(receiverMap.get("receiver_name"));
            orderDto.setReceiver_hp1(receiverMap.get("receiver_hp1"));
            orderDto.setReceiver_hp2(receiverMap.get("receiver_hp2"));
            orderDto.setReceiver_hp3(receiverMap.get("receiver_hp3"));
            orderDto.setDelivery_address(receiverMap.get("delivery_address"));
            orderDto.setPay_method(receiverMap.get("pay_method"));
            orderDto.setOrderer_hp(orderer_hp);
        }

        orderService.addNewOrder(myOrderList);
        mav.addObject("myOrderInfo", receiverMap);
        mav.addObject("myOrderList", myOrderList);
        return mav;
    }
}