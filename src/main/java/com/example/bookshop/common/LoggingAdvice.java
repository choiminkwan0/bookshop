package com.example.bookshop.common;

import lombok.extern.slf4j.Slf4j;
import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.Around;
import org.aspectj.lang.annotation.Aspect;
import org.aspectj.lang.annotation.Pointcut;
import org.springframework.stereotype.Component;

@Slf4j
@Aspect
@Component
public class LoggingAdvice {
    @Pointcut("execution(* com.example.bookshop..service.*.*(..))")
    private void loggingTarget() {}

    @Around("loggingTarget()")
    public Object logAround(ProceedingJoinPoint pjp) throws Throwable {
        long start = System.currentTimeMillis();
        Object result = pjp.proceed();
        log.info("{} execution time: {}ms", pjp.getSignature().getName(), (System.currentTimeMillis() - start));
        return result;
    }
}