package com.example.bookshop.common;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

public class DateUtils {
    public static String[] calcSearchPeriod(String period) {
        LocalDate endDate = LocalDate.now();
        LocalDate beginDate = switch (period != null ? period : "four_month") {
            case "one_week"    -> endDate.minusWeeks(1);
            case "two_week"    -> endDate.minusWeeks(2);
            case "one_month"   -> endDate.minusMonths(1);
            case "two_month"   -> endDate.minusMonths(2);
            case "three_month" -> endDate.minusMonths(3);
            default            -> endDate.minusMonths(4);
        };
        return new String[] { 
            beginDate.format(DateTimeFormatter.ISO_DATE), 
            endDate.format(DateTimeFormatter.ISO_DATE) 
        };
    }
}