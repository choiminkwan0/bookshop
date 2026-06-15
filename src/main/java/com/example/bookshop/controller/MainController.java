package com.example.bookshop.controller;

import com.example.bookshop.service.GoodsService;
import com.example.bookshop.dto.GoodsDto; // 1. GoodsVO를 가져옵니다 (경로가 다를 수 있으니 확인하세요!)
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import java.util.List; // 2. List를 가져옵니다
import java.util.Map;  // 3. Map을 가져옵니다

@Controller
@RequiredArgsConstructor
public class MainController {

    private final GoodsService goodsService;

    // http://localhost:8080/main 으로 접속
    @GetMapping("/main")
    public String main(HttpSession session, Model model) {
        session.setAttribute("side_menu", "user");
        model.addAttribute("goodsMap", goodsService.listGoods());
        
        // 인터셉터 없이 여기서 바로 bodyView 경로를 넘겨줍니다.
        model.addAttribute("bodyView", "main/main");
        
        // 레이아웃 파일을 호출하면, 그 안에서 ${bodyView}를 포함합니다.
        return "common/layout";
    }
}