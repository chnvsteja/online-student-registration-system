package com.college.registration.util;

import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.util.LinkedHashMap;
import java.util.Map;
import javax.servlet.http.HttpServletRequest;

/** Small helpers for request handling. */
public final class WebUtil {

    private WebUtil() {
    }

    /**
     * Copies the submitted form fields into a trimmed map so a form can be redisplayed after
     * validation errors. Password fields and internal fields (starting with "_") are never copied.
     */
    public static Map<String, String> formMap(HttpServletRequest request) {
        Map<String, String> form = new LinkedHashMap<String, String>();
        for (Map.Entry<String, String[]> e : request.getParameterMap().entrySet()) {
            String name = e.getKey();
            if (name.startsWith("_") || name.toLowerCase().contains("password")) {
                continue;
            }
            String[] values = e.getValue();
            form.put(name, values == null || values.length == 0 || values[0] == null ? "" : values[0].trim());
        }
        return form;
    }

    /** Builds "a=1&b=2" from the non-empty entries (URL-encoded) for pagination links. */
    public static String queryString(Map<String, String> params) {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> e : params.entrySet()) {
            if (e.getValue() == null || e.getValue().trim().isEmpty()) {
                continue;
            }
            if (sb.length() > 0) {
                sb.append('&');
            }
            sb.append(encode(e.getKey())).append('=').append(encode(e.getValue().trim()));
        }
        return sb.toString();
    }

    private static String encode(String s) {
        try {
            return URLEncoder.encode(s, "UTF-8");
        } catch (UnsupportedEncodingException ex) {
            throw new IllegalStateException(ex);
        }
    }

    /** Quotes a CSV cell and neutralises spreadsheet formula injection. */
    public static String csvCell(String value) {
        String v = value == null ? "" : value;
        if (!v.isEmpty()) {
            char c = v.charAt(0);
            if (c == '=' || c == '+' || c == '-' || c == '@' || c == '\t' || c == '\r') {
                v = "'" + v;
            }
        }
        return "\"" + v.replace("\"", "\"\"") + "\"";
    }
}
