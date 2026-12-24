
package com.cvmatch.api.config;

import com.cvmatch.api.service.JwtService;

import io.jsonwebtoken.JwtException;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.Collections;

@Component
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    private final JwtService jwtService;

    public JwtAuthenticationFilter(JwtService jwtService) {
        this.jwtService = jwtService;
    }

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain
    ) throws ServletException, IOException {

        String authHeader = request.getHeader("Authorization");

        // Diagnostic : vérifier la réception du JWT
        System.out.println("========== JWT DEBUG ==========");
        System.out.println("REQUEST URI: " + request.getRequestURI());
        System.out.println("HTTP METHOD: " + request.getMethod());
        System.out.println("AUTH HEADER PRESENT: " + (authHeader != null));
        System.out.println(
                "AUTH HEADER STARTS WITH BEARER: "
                + (authHeader != null && authHeader.startsWith("Bearer "))
        );

        // Vérifier la présence du Bearer Token
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            System.out.println("JWT RESULT: Authorization header missing or invalid");
            filterChain.doFilter(request, response);
            return;
        }

        String token = authHeader.substring(7);

        try {
            // Extraire l'email du JWT
            String email = jwtService.extractEmail(token);

            System.out.println("JWT EMAIL EXTRACTED: " + (email != null));

            // Vérifier et authentifier l'utilisateur
            if (email != null
                    && SecurityContextHolder.getContext().getAuthentication() == null
                    && jwtService.isTokenValid(token, email)) {

                UsernamePasswordAuthenticationToken authentication =
                        new UsernamePasswordAuthenticationToken(
                                email,
                                null,
                                Collections.emptyList()
                        );

                authentication.setDetails(
                        new WebAuthenticationDetailsSource()
                                .buildDetails(request)
                );

                SecurityContextHolder.getContext()
                        .setAuthentication(authentication);

                System.out.println("JWT RESULT: AUTHENTICATION SUCCESS");

            } else {
                System.out.println("JWT RESULT: TOKEN NOT VALID");
            }

        } catch (JwtException | IllegalArgumentException exception) {

            SecurityContextHolder.clearContext();

            System.out.println("JWT RESULT: VALIDATION ERROR");
            System.out.println("ERROR TYPE: " + exception.getClass().getSimpleName());
            System.out.println("ERROR MESSAGE: " + exception.getMessage());
        }

        System.out.println("================================");

        filterChain.doFilter(request, response);
    }
}
