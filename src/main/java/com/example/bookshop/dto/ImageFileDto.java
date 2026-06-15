package com.example.bookshop.dto;

import lombok.Data;

@Data
public class ImageFileDto {
    private int goods_id;
    private int image_id;
    private String fileName;
    private String fileType;
    private String reg_id;
}