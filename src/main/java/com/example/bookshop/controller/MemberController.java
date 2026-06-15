package com.example.bookshop.controller;

import com.example.bookshop.dto.MemberDto;
import com.example.bookshop.service.MemberService;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@Controller
@RequestMapping("/member")
@RequiredArgsConstructor
public class MemberController {

    private final MemberService memberService;

    // 1. 로그인 페이지 - 레이아웃 적용
    @GetMapping("/loginForm")
    public String loginForm(Model model) {
        model.addAttribute("bodyView", "member/loginForm");
        return "common/layout";
    }

    // 2. 로그인 처리 - 리다이렉트이므로 레이아웃 제외
    @PostMapping("/login")
    public String login(@RequestParam("memberId") String memberId,
                        @RequestParam("memberPw") String memberPw,
                        HttpSession session) {

        Map<String, Object> loginMap = new HashMap<>();
        loginMap.put("member_id", memberId);
        loginMap.put("member_pw", memberPw);

        MemberDto memberDto = memberService.login(loginMap);

        if (memberDto != null) {
            session.setAttribute("isLogOn", true);
            session.setAttribute("memberInfo", memberDto);
            return "redirect:/main";
        }

        session.setAttribute("message", "fail");
        return "redirect:/member/loginForm";
    }

    // 3. 로그아웃 - 리다이렉트이므로 레이아웃 제외
    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/main";
    }

    // 4. 회원가입 폼 - 레이아웃 적용
    @GetMapping("/memberForm")
    public String memberForm(Model model) {
        model.addAttribute("bodyView", "member/memberForm");
        return "common/layout";
    }

    // 5. 회원가입 처리 - 리다이렉트이므로 레이아웃 제외
    @PostMapping("/join")
    public String addMember(@ModelAttribute MemberDto memberDto) {
        memberService.addMember(memberDto);
        return "redirect:/member/loginForm";
    }

    // 6. 아이디 중복 체크 - 비동기 데이터 처리는 레이아웃 제외
    @PostMapping("/check-duplicate")
    @ResponseBody
    public String checkDuplicate(@RequestParam("id") String id) {
        return memberService.overlapped(id);
    }
}