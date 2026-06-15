package com.example.bookshop.service;

import com.example.bookshop.dto.MemberDto;
import com.example.bookshop.repository.AdminMemberRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Service
@Transactional(readOnly = true)
@RequiredArgsConstructor
public class AdminMemberService {
    private final AdminMemberRepository adminMemberRepository;

    public List<MemberDto> listMember(Map<String, Object> condMap) {
        // 1. 파라미터 체크 (null 또는 빈 문자열 체크)
        if (condMap.get("beginYear") == null || condMap.get("beginYear").toString().isEmpty()) {
            condMap.put("beginYear", "2018");
            condMap.put("beginMonth", "01");
            condMap.put("beginDay", "01");
            
            LocalDate now = LocalDate.now();
            condMap.put("endYear", String.valueOf(now.getYear()));
            condMap.put("endMonth", String.format("%02d", now.getMonthValue()));
            condMap.put("endDay", String.format("%02d", now.getDayOfMonth()));
        }
        
        // 2. 페이징 처리
        condMap.putIfAbsent("chapter", 1);
        condMap.putIfAbsent("pageNum", 1);
        
        // 디버깅 로그 추가 (이게 콘솔에 뭐라고 찍히는지 꼭 확인하세요)
        System.out.println(">>> 서비스 리포지토리 전달 전 condMap: " + condMap);
        
        return adminMemberRepository.listMember(condMap);
    }

    public MemberDto memberDetail(String member_id) {
        return adminMemberRepository.memberDetail(member_id);
    }

    @Transactional
    public void modifyMemberInfo(Map<String, Object> memberMap) {
        adminMemberRepository.modifyMemberInfo(memberMap);
    }
}