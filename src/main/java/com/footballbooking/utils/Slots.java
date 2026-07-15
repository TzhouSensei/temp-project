package com.footballbooking.utils;

/** 9 ca cố định / ngày — mỗi ca 2 giờ theo quy định đặt sân. */
public final class Slots {
    private Slots() {}

    /** [buoi, so_ca, gio_bat_dau, gio_ket_thuc, nhan_hien_thi] */
    public static final String[][] DATA = {
            {"Sáng", "1", "06:00", "08:00", "06:00-08:00"},
            {"Sáng", "2", "08:00", "10:00", "08:00-10:00"},
            {"Sáng", "3", "10:00", "12:00", "10:00-12:00"},
            {"Chiều", "4", "12:00", "14:00", "12:00-14:00"},
            {"Chiều", "5", "14:00", "16:00", "14:00-16:00"},
            {"Chiều", "6", "16:00", "18:00", "16:00-18:00"},
            {"Tối", "7", "18:00", "20:00", "18:00-20:00"},
            {"Tối", "8", "20:00", "22:00", "20:00-22:00"},
            {"Tối", "9", "22:00", "23:00", "22:00-23:00"}
    };

    public static String[] get(int ca) {
        for (String[] s : DATA) {
            if (Integer.parseInt(s[1]) == ca) return s;
        }
        throw new IllegalArgumentException("Ca không hợp lệ: " + ca);
    }

    public static boolean valid(int ca) {
        return ca >= 1 && ca <= 9;
    }
}