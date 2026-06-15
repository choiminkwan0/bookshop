package com.example.bookshop.service;

import com.example.bookshop.dto.MemberDto;
import com.example.bookshop.repository.MemberRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Map;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MemberService {

    private final MemberRepository memberRepository;

    // 1. 로그인 (컨트롤러에서 Map을 전달받도록 수정)
    public MemberDto login(Map<String, Object> loginMap) {
        return memberRepository.login(loginMap);
    }

    // 2. 회원가입
    @Transactional
    public void addMember(MemberDto memberDto) {
        memberRepository.insertNewMember(memberDto);
    }

    // 3. 아이디 중복 체크
    public String overlapped(String id) {
        return memberRepository.selectOverlappedID(id);
    }
}