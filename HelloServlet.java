package com.example.app;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Minimal servlet used to confirm the WAR file was built and deployed
 * correctly by the Jenkins pipeline. Visit /app/hello after deployment.
 */
@WebServlet("/hello")
public class HelloServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html");
        response.getWriter().println("<h1>Hello from the Jenkins + Maven + Tomcat pipeline!</h1>");
        response.getWriter().println("<p>If you can see this, the build and deployment succeeded.</p>");
    }
}
