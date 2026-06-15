package com.example.bookshop.controller;

import com.example.bookshop.service.AdminMemberService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.Calendar;
import java.util.HashMap;
import java.util.Map;

@Controller
@RequestMapping("/admin/member")
@RequiredArgsConstructor
public class AdminMemberController {

    private final AdminMemberService adminMemberService;

    @ModelAttribute("sideMenu")
    public String addSideMenu() {
        return "adminMode";
    }

    // 1. 회원 관리 메인 (목록 및 검색) - 원본 로직 호환 버전
    @RequestMapping(value = "/adminMemberMain", method = {RequestMethod.GET, RequestMethod.POST})
    public String adminMemberMain(@RequestParam(required = false) Map<String, Object> condMap,
                                  @RequestParam(value = "chapter", defaultValue = "1") int chapter,
                                  @RequestParam(value = "pageNum", defaultValue = "1") int pageNum,
                                  Model model) {
        
        Calendar cal = Calendar.getInstance();
        int endYear = cal.get(Calendar.YEAR);
        int endMonth = cal.get(Calendar.MONTH) + 1;
        int endDay = cal.get(Calendar.DAY_OF_MONTH);
        
        if (condMap == null) condMap = new HashMap<>();
        
        // 날짜가 안 넘어왔을 때 기본값 설정 (원본 로직 반영)
        if (condMap.get("beginYear") == null) {
            condMap.put("beginYear", String.valueOf(endYear));
            condMap.put("beginMonth", String.format("%02d", endMonth));
            condMap.put("beginDay", String.format("%02d", endDay));
            condMap.put("endYear", String.valueOf(endYear));
            condMap.put("endMonth", String.format("%02d", endMonth));
            condMap.put("endDay", String.format("%02d", endDay));
        }

        // [중요] 원본 MyBatis 쿼리가 기대하는 beginDate, endDate 형식으로 가공
        String beginDate = condMap.get("beginYear") + "-" + condMap.get("beginMonth") + "-" + condMap.get("beginDay");
        String endDate = condMap.get("endYear") + "-" + condMap.get("endMonth") + "-" + condMap.get("endDay");
        condMap.put("beginDate", beginDate);
        condMap.put("endDate", endDate);
        
        // 페이징 정보 세팅
        condMap.put("chapter", chapter);
        condMap.put("pageNum", pageNum);
        
        // 서비스 호출 및 모델 담기
        model.addAttribute("memberList", adminMemberService.listMember(condMap));
        model.addAttribute("section", chapter);
        model.addAttribute("endYear", endYear);
        model.addAttribute("endMonth", endMonth);
        model.addAttribute("endDay", endDay);
        model.addAttribute("bodyView", "admin/member/adminMemberMain");
        
        System.out.println(">>> [디버그] 최종 검색 조건: " + condMap);
        
        return "common/layout";
    }

    // 2. 회원 상세 조회
    @GetMapping("/memberDetail")
    public String memberDetail(@RequestParam String member_id, Model model) {
        model.addAttribute("memberInfo", adminMemberService.memberDetail(member_id));
        model.addAttribute("bodyView", "admin/member/memberDetail");
        return "common/layout";
    }

    // 3. 회원 정보 수정 처리
    @PostMapping("/modifyMemberInfo")
    public String modifyMemberInfo(@RequestParam Map<String, Object> memberMap) {
        adminMemberService.modifyMemberInfo(memberMap);
        return "redirect:/admin/member/memberDetail?member_id=" + memberMap.get("member_id");
    }
}