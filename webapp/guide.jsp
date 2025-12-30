<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="org.bson.Document" %>
<%@ page import="com.mongodb.client.MongoCollection" %>
<%@ page import="com.mongodb.client.MongoDatabase" %>
<%@ page import="com.mongodb.client.model.Filters" %>
<%@ page import="com.tourguide.util.MongoDBConnection" %>
<%
    // Check if user is logged in
    String username = (String) session.getAttribute("username");
    String userType = (String) session.getAttribute("userType");
    
    if (username == null || !"guide".equals(userType)) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    // Get existing guide profile if any
    MongoDatabase database = MongoDBConnection.getDatabase();
    MongoCollection<Document> guidesCollection = database.getCollection("guides");
    Document guideProfile = guidesCollection.find(Filters.eq("username", username)).first();
    
    // Get form values or existing profile values
    String name = guideProfile != null ? guideProfile.getString("name") : "";
    String location = guideProfile != null ? guideProfile.getString("location") : "";
    String language = guideProfile != null ? guideProfile.getString("language") : "";
    String cost = guideProfile != null ? guideProfile.getString("cost") : "";
    String phone = guideProfile != null ? guideProfile.getString("phone") : "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Guide Profile - Intelligent Tour Guide Finder</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        body {
            background: linear-gradient(180deg, #a78bfa 0%, #7c3aed 100%);
            min-height: 100vh;
            padding: 2rem;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        .guide-container {
            max-width: 600px;
            margin: 0 auto;
        }
        .guide-card {
            background: white;
            border-radius: 20px;
            padding: 2.5rem;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            position: relative;
            overflow: hidden;
        }
        .guide-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
        }
        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            padding-bottom: 1.5rem;
            border-bottom: 2px solid #f0f4ff;
        }
        .card-header h2 {
            color: #1e293b;
            font-size: 1.75rem;
            font-weight: 700;
            margin: 0;
        }
        .logout-btn {
            background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%);
            color: white;
            padding: 0.625rem 1.25rem;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            font-size: 0.9rem;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(239, 68, 68, 0.3);
        }
        .logout-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(239, 68, 68, 0.4);
        }
        .welcome-msg {
            color: #64748b;
            font-size: 1rem;
            margin-bottom: 1.5rem;
        }
        .welcome-msg strong {
            color: #667eea;
            font-weight: 700;
        }
        .success-msg {
            background: linear-gradient(135deg, #10b981 0%, #059669 100%);
            color: white;
            padding: 1rem;
            border-radius: 10px;
            margin-bottom: 1.5rem;
            text-align: center;
            font-weight: 500;
            box-shadow: 0 4px 15px rgba(16, 185, 129, 0.3);
            animation: slideIn 0.5s ease-out;
        }
        @keyframes slideIn {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        .profile-form {
            margin-top: 1.5rem;
        }
        .form-group {
            margin-bottom: 1.5rem;
        }
        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            color: #334155;
            font-weight: 600;
            font-size: 0.9rem;
        }
        .form-group input {
            width: 100%;
            padding: 0.875rem 1rem;
            border: 2px solid #e2e8f0;
            border-radius: 10px;
            font-size: 1rem;
            transition: all 0.3s ease;
            background: #f8fafc;
            box-sizing: border-box;
        }
        .form-group input:focus {
            outline: none;
            border-color: #667eea;
            background: white;
            box-shadow: 0 0 0 4px rgba(102, 126, 234, 0.1);
        }
        .save-btn {
            width: 100%;
            padding: 1rem;
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(102, 126, 234, 0.3);
            margin-top: 1rem;
        }
        .save-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 25px rgba(102, 126, 234, 0.4);
        }
        .save-btn:active {
            transform: translateY(0);
        }
        @keyframes slideInModal {
            from { opacity: 0; transform: translateY(-30px); }
            to { opacity: 1; transform: translateY(0); }
        }
        @keyframes slideOutAlert {
            from { opacity: 1; transform: translateY(0); }
            to { opacity: 0; transform: translateY(-30px); }
        }
    </style>
</head>
<body>
    <div class="guide-container">
        <div class="guide-card">
            <div class="card-header">
                <h2>Guide Profile</h2>
                <a href="LogoutServlet" class="logout-btn">Logout</a>
            </div>
            
            <div class="welcome-msg">
                Welcome, <strong><%= username %></strong>!
            </div>
            
            <% 
                String success = request.getParameter("success");
                if (success != null) {
            %>
                <div class="success-msg"><%= success %></div>
            <% } %>
            
            <form action="GuideServlet" method="post" class="profile-form">
                <div class="form-group">
                    <label for="name">Name</label>
                    <input type="text" id="name" name="name" value="<%= name %>" required placeholder="Enter your full name">
                </div>
                
                <div class="form-group">
                    <label for="location">Location</label>
                    <input type="text" id="location" name="location" value="<%= location %>" required placeholder="Enter your location">
                </div>
                
                <div class="form-group">
                    <label for="language">Language</label>
                    <input type="text" id="language" name="language" value="<%= language %>" required placeholder="e.g., English, Spanish, French">
                </div>
                
                <div class="form-group">
                    <label for="cost">Cost (per day)</label>
                    <input type="text" id="cost" name="cost" value="<%= cost %>" required placeholder="Enter your daily rate">
                </div>
                
                <div class="form-group">
                    <label for="phone">Phone</label>
                    <input type="text" id="phone" name="phone" value="<%= phone %>" required placeholder="Enter your phone number">
                </div>
                
                <button type="submit" class="save-btn">Save Profile</button>
            </form>

            <div style="margin-top: 2rem; padding-top: 2rem; border-top: 2px solid #f0f4ff;">
                <h3 style="color: #1e293b; margin-bottom: 1rem; font-size: 1.25rem;">📋 Booking Requests</h3>
                <button type="button" onclick="loadBookingRequests()" style="width: 100%; padding: 0.875rem; background: linear-gradient(135deg, #10b981 0%, #059669 100%); color: white; border: none; border-radius: 10px; font-weight: 600; font-size: 1rem; cursor: pointer; transition: all 0.3s ease; box-shadow: 0 4px 15px rgba(16, 185, 129, 0.3);">View Pending Booking Requests</button>
            </div>
        </div>
    </div>

    <script>
        function showAlert(message, type) {
            if (!type) type = 'info';
            const alertDiv = document.createElement('div');
            alertDiv.textContent = message;
            
            let bgColor = '#3b82f6';
            if (type === 'success') bgColor = '#10b981';
            if (type === 'error') bgColor = '#ef4444';
            
            alertDiv.style.cssText = 'position: fixed; top: 20px; right: 20px; padding: 1rem 1.5rem; background: ' + bgColor + '; color: white; border-radius: 8px; font-weight: 600; z-index: 2000; box-shadow: 0 4px 15px rgba(0,0,0,0.2); animation: slideInModal 0.3s ease;';
            
            document.body.appendChild(alertDiv);
            
            setTimeout(() => {
                alertDiv.style.animation = 'slideOutAlert 0.3s ease';
                setTimeout(() => alertDiv.remove(), 300);
            }, 4000);
        }

        async function loadBookingRequests() {
            try {
                const response = await fetch('BookingRequestServlet?action=getRequests');
                const requests = await response.json();
                
                if (requests && requests.length > 0) {
                    displayBookingRequests(requests);
                } else {
                    showAlert('No pending booking requests at this time', 'info');
                }
            } catch (error) {
                console.error('Error loading booking requests:', error);
                showAlert('Failed to load booking requests', 'error');
            }
        }

        function displayBookingRequests(requests) {
            const modal = document.createElement('div');
            modal.id = 'bookingRequestsModal';
            
            let html = '<div style="background: white; border-radius: 15px; width: 90%; max-width: 700px; box-shadow: 0 20px 60px rgba(0,0,0,0.3); animation: slideInModal 0.3s ease; max-height: 80vh; overflow-y: auto; z-index: 1500;">';
            html += '<div style="display: flex; justify-content: space-between; align-items: center; padding: 1.5rem; border-bottom: 2px solid #e2e8f0; position: sticky; top: 0; background: white;">';
            html += '<h2 style="margin: 0; font-size: 1.5rem; color: #1e293b;">Booking Requests (' + requests.length + ')</h2>';
            html += '<button onclick="closeBookingRequestsModal()" style="background: none; border: none; font-size: 1.5rem; cursor: pointer; color: #94a3b8;">✕</button>';
            html += '</div>';
            html += '<div style="padding: 1.5rem;">';
            
            requests.forEach(function(request) {
                html += '<div style="border: 2px solid #e2e8f0; border-radius: 12px; padding: 1.5rem; margin-bottom: 1rem; background: #f8fafc;">';
                html += '<div style="display: flex; justify-content: space-between; align-items: start; margin-bottom: 1rem;">';
                html += '<div>';
                html += '<h4 style="margin: 0; color: #1e293b; font-size: 1.1rem;">' + request.touristUsername + '</h4>';
                html += '<p style="margin: 0.25rem 0 0 0; color: #94a3b8; font-size: 0.85rem;">Requested: ' + request.requestedAt + '</p>';
                html += '</div>';
                html += '</div>';
                html += '<div style="background: white; padding: 1rem; border-radius: 8px; margin-bottom: 1rem;">';
                html += '<p style="margin: 0.5rem 0; color: #1e293b;"><strong>📅 Preferred Date:</strong> ' + request.tourDate + '</p>';
                html += '<p style="margin: 0.5rem 0; color: #1e293b;"><strong>📍 Location:</strong> ' + request.tourLocation + '</p>';
                if (request.notes) {
                    html += '<p style="margin: 0.5rem 0; color: #1e293b;"><strong>📝 Notes:</strong> ' + request.notes + '</p>';
                }
                html += '</div>';
                html += '<div style="display: flex; gap: 1rem;">';
                html += '<button onclick="acceptBookingRequest(\'' + request.id + '\', \'' + request.touristUsername + '\')" style="flex: 1; padding: 0.75rem; background: linear-gradient(135deg, #10b981 0%, #059669 100%); color: white; border: none; border-radius: 8px; cursor: pointer; font-weight: 600; transition: all 0.3s ease; box-shadow: 0 4px 15px rgba(16, 185, 129, 0.3);">✓ Accept</button>';
                html += '<button onclick="rejectBookingRequest(\'' + request.id + '\', \'' + request.touristUsername + '\')" style="flex: 1; padding: 0.75rem; background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%); color: white; border: none; border-radius: 8px; cursor: pointer; font-weight: 600; transition: all 0.3s ease; box-shadow: 0 4px 15px rgba(239, 68, 68, 0.3);">✕ Reject</button>';
                html += '</div>';
                html += '</div>';
            });
            
            html += '</div>';
            html += '</div>';
            
            modal.innerHTML = html;
            modal.style.cssText = 'position: fixed; top: 0; left: 0; right: 0; bottom: 0; background: rgba(0, 0, 0, 0.6); display: flex; justify-content: center; align-items: center; z-index: 1400; overflow-y: auto; padding: 2rem;';
            
            document.body.appendChild(modal);
            
            modal.addEventListener('click', function(e) {
                if (e.target === modal) {
                    closeBookingRequestsModal();
                }
            });
        }

        function closeBookingRequestsModal() {
            const modal = document.getElementById('bookingRequestsModal');
            if (modal) {
                modal.remove();
            }
        }

        async function acceptBookingRequest(requestId, touristUsername) {
            if (!confirm('Accept booking request from ' + touristUsername + '?')) {
                return;
            }
            
            try {
                const response = await fetch('BookingRequestServlet', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded'
                    },
                    body: 'action=accept&requestId=' + encodeURIComponent(requestId) + '&touristUsername=' + encodeURIComponent(touristUsername)
                });
                
                const data = await response.json();
                
                if (data.success) {
                    showAlert('✓ Booking request accepted! Tourist will be notified.', 'success');
                    closeBookingRequestsModal();
                    setTimeout(loadBookingRequests, 1500);
                } else {
                    showAlert('Failed to accept booking request', 'error');
                }
            } catch (error) {
                console.error('Error accepting booking request:', error);
                showAlert('An error occurred', 'error');
            }
        }

        async function rejectBookingRequest(requestId, touristUsername) {
            if (!confirm('Reject booking request from ' + touristUsername + '?')) {
                return;
            }
            
            try {
                const response = await fetch('BookingRequestServlet', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded'
                    },
                    body: 'action=reject&requestId=' + encodeURIComponent(requestId) + '&touristUsername=' + encodeURIComponent(touristUsername)
                });
                
                const data = await response.json();
                
                if (data.success) {
                    showAlert('✓ Booking request rejected.', 'success');
                    closeBookingRequestsModal();
                    setTimeout(loadBookingRequests, 1500);
                } else {
                    showAlert('Failed to reject booking request', 'error');
                }
            } catch (error) {
                console.error('Error rejecting booking request:', error);
                showAlert('An error occurred', 'error');
            }
        }
    </script>
</body>
</html>


