package com.example.bookshop.dto;

import lombok.Data;

@Data
public class CartDto {
    private int cart_id;
    private int goods_id;
    private String member_id;
    private int cart_goods_qty;
    private String creDate;
}