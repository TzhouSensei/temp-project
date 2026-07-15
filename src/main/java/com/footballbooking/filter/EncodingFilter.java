package com.footballbooking.filter; import jakarta.servlet.*; import jakarta.servlet.annotation.*; import java.io.*;
@WebFilter("/*") public class EncodingFilter implements Filter {public void doFilter(ServletRequest q,ServletResponse p,FilterChain c)throws IOException,ServletException{q.setCharacterEncoding("UTF-8");p.setCharacterEncoding("UTF-8");c.doFilter(q,p);}}
