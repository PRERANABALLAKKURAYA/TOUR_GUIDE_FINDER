package com.tourguide.servlet;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.bson.Document;
import com.mongodb.client.MongoCollection;
import com.mongodb.client.MongoDatabase;
import com.mongodb.client.model.Filters;
import com.tourguide.util.MongoDBConnection;

/**
 * Servlet to handle booking requests from tourists to guides
 * Allows tourists to send booking requests to specific guides
 * Allows guides to view and accept/reject booking requests
 */
@WebServlet("/BookingRequestServlet")
public class BookingRequestServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Check if user is logged in
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("username");
        String userType = (String) session.getAttribute("userType");
        
        if (username == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Not logged in");
            return;
        }
        
        // Get action parameter
        String action = request.getParameter("action");
        
        if ("getRequests".equals(action) && "guide".equals(userType)) {
            // Guide fetching their booking requests
            getBookingRequests(request, response, username);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
        }
    }
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Check if user is logged in
        HttpSession session = request.getSession();
        String touristUsername = (String) session.getAttribute("username");
        String userType = (String) session.getAttribute("userType");
        
        if (touristUsername == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Not logged in");
            return;
        }
        
        // Get form parameters
        String action = request.getParameter("action");
        
        if ("submit".equals(action) && "tourist".equals(userType)) {
            // Tourist submitting a booking request
            submitBookingRequest(request, response, touristUsername);
        } else if ("accept".equals(action) && "guide".equals(userType)) {
            // Guide accepting a booking request
            acceptBookingRequest(request, response, touristUsername);
        } else if ("reject".equals(action) && "guide".equals(userType)) {
            // Guide rejecting a booking request
            rejectBookingRequest(request, response, touristUsername);
        } else if ("getRequests".equals(action) && "guide".equals(userType)) {
            // Guide fetching their booking requests
            getBookingRequests(request, response, touristUsername);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
        }
    }
    
    /**
     * Tourist submits a booking request to a guide
     */
    private void submitBookingRequest(HttpServletRequest request, HttpServletResponse response, 
            String touristUsername) throws IOException {
        
        String guideUsername = request.getParameter("guideUsername");
        String tourDate = request.getParameter("tourDate");
        String tourLocation = request.getParameter("tourLocation");
        String notes = request.getParameter("notes");
        
        if (guideUsername == null || guideUsername.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Guide username required");
            return;
        }
        
        // Get MongoDB database
        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> bookingRequestsCollection = database.getCollection("bookingRequests");
        
        // Create booking request document
        LocalDateTime now = LocalDateTime.now();
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
        
        Document bookingRequest = new Document()
            .append("touristUsername", touristUsername)
            .append("guideUsername", guideUsername)
            .append("tourDate", tourDate)
            .append("tourLocation", tourLocation)
            .append("notes", notes)
            .append("status", "pending") // pending, accepted, rejected
            .append("requestedAt", now.format(formatter));
        
        // Insert booking request
        try {
            bookingRequestsCollection.insertOne(bookingRequest);
            response.setStatus(HttpServletResponse.SC_OK);
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": true, \"message\": \"Booking request sent successfully\"}");
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": false, \"message\": \"Failed to submit booking request\"}");
            e.printStackTrace();
        }
    }
    
    /**
     * Guide accepts a booking request
     */
    private void acceptBookingRequest(HttpServletRequest request, HttpServletResponse response, 
            String guideUsername) throws IOException {
        
        String requestId = request.getParameter("requestId");
        String touristUsername = request.getParameter("touristUsername");
        
        if (requestId == null || requestId.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Request ID required");
            return;
        }
        
        // Get MongoDB database
        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> bookingRequestsCollection = database.getCollection("bookingRequests");
        
        try {
            // Update status to accepted
            bookingRequestsCollection.updateOne(
                Filters.eq("_id", new org.bson.types.ObjectId(requestId)),
                new Document("$set", new Document("status", "accepted"))
            );
            
            response.setStatus(HttpServletResponse.SC_OK);
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": true, \"message\": \"Booking request accepted\"}");
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": false, \"message\": \"Failed to accept booking request\"}");
            e.printStackTrace();
        }
    }
    
    /**
     * Guide rejects a booking request
     */
    private void rejectBookingRequest(HttpServletRequest request, HttpServletResponse response, 
            String guideUsername) throws IOException {
        
        String requestId = request.getParameter("requestId");
        
        if (requestId == null || requestId.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Request ID required");
            return;
        }
        
        // Get MongoDB database
        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> bookingRequestsCollection = database.getCollection("bookingRequests");
        
        try {
            // Update status to rejected
            bookingRequestsCollection.updateOne(
                Filters.eq("_id", new org.bson.types.ObjectId(requestId)),
                new Document("$set", new Document("status", "rejected"))
            );
            
            response.setStatus(HttpServletResponse.SC_OK);
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": true, \"message\": \"Booking request rejected\"}");
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": false, \"message\": \"Failed to reject booking request\"}");
            e.printStackTrace();
        }
    }
    
    /**
     * Guide retrieves their pending booking requests
     */
    private void getBookingRequests(HttpServletRequest request, HttpServletResponse response, 
            String guideUsername) throws IOException {
        
        // Get MongoDB database
        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> bookingRequestsCollection = database.getCollection("bookingRequests");
        
        try {
            // Find all pending booking requests for this guide
            java.util.List<Document> requests = new java.util.ArrayList<>();
            bookingRequestsCollection.find(
                Filters.and(
                    Filters.eq("guideUsername", guideUsername),
                    Filters.eq("status", "pending")
                )
            ).into(requests);
            
            // Convert to JSON response
            StringBuilder jsonResponse = new StringBuilder("[");
            for (int i = 0; i < requests.size(); i++) {
                Document doc = requests.get(i);
                jsonResponse.append("{");
                jsonResponse.append("\"id\":\"").append(doc.getObjectId("_id")).append("\",");
                jsonResponse.append("\"touristUsername\":\"").append(doc.getString("touristUsername")).append("\",");
                jsonResponse.append("\"tourDate\":\"").append(doc.getString("tourDate")).append("\",");
                jsonResponse.append("\"tourLocation\":\"").append(doc.getString("tourLocation")).append("\",");
                jsonResponse.append("\"notes\":\"").append(doc.getString("notes")).append("\",");
                jsonResponse.append("\"requestedAt\":\"").append(doc.getString("requestedAt")).append("\"");
                jsonResponse.append("}");
                if (i < requests.size() - 1) {
                    jsonResponse.append(",");
                }
            }
            jsonResponse.append("]");
            
            response.setStatus(HttpServletResponse.SC_OK);
            response.setContentType("application/json");
            response.getWriter().write(jsonResponse.toString());
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.setContentType("application/json");
            response.getWriter().write("[]");
            e.printStackTrace();
        }
    }
}
