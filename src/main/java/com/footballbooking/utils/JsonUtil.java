package com.footballbooking.utils;

import java.util.List;
import java.util.Map;

/** Tiện ích xuất JSON đơn giản cho AJAX (không cần thư viện bên thứ ba). */
public final class JsonUtil {
    private JsonUtil() {}

    public static String stringify(Object value) {
        if (value == null) return "null";
        if (value instanceof String s) return "\"" + escape(s) + "\"";
        if (value instanceof Number || value instanceof Boolean) return value.toString();
        if (value instanceof Map<?, ?> map) return object(map);
        if (value instanceof List<?> list) return array(list);
        return "\"" + escape(String.valueOf(value)) + "\"";
    }

    private static String object(Map<?, ?> map) {
        StringBuilder sb = new StringBuilder("{");
        boolean first = true;
        for (Map.Entry<?, ?> e : map.entrySet()) {
            if (!first) sb.append(',');
            first = false;
            sb.append(stringify(String.valueOf(e.getKey()))).append(':').append(stringify(e.getValue()));
        }
        return sb.append('}').toString();
    }

    private static String array(List<?> list) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) sb.append(',');
            sb.append(stringify(list.get(i)));
        }
        return sb.append(']').toString();
    }

    private static String escape(String s) {
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}
