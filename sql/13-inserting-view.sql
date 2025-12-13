-- ===============================
-- VIEWS FOR COMMON QUERIES
-- ===============================

-- Dashboard Statistics View
CREATE VIEW View_Dashboard_Stats AS
SELECT 
    (SELECT COUNT(*) FROM Account_Info WHERE role_ID = (SELECT role_ID FROM Role WHERE role_name = 'Tourist')) AS total_tourists,
    (SELECT COUNT(*) FROM Guide g JOIN Account_Info ai ON g.account_ID = ai.account_ID WHERE ai.account_status = 'Active') AS active_guides,
    (SELECT COUNT(*) FROM Booking WHERE booking_status NOT IN ('Cancelled','Failed')) AS total_bookings,
    (SELECT COUNT(*) FROM Booking WHERE DATE(booking_created_at) = CURDATE()) AS bookings_today,
    (SELECT COUNT(*) FROM Booking WHERE booking_status = 'Pending for Approval') AS pending_bookings,
    (SELECT COALESCE(SUM(paymentinfo_total_amount), 0) FROM Payment_Info WHERE MONTH(paymentinfo_date) = MONTH(CURDATE()) AND YEAR(paymentinfo_date) = YEAR(CURDATE())) AS monthly_revenue,
    (SELECT COUNT(*) FROM Support_Tickets WHERE ticket_status IN ('open','in_progress')) AS open_tickets,
    (SELECT COUNT(*) FROM Disputes WHERE dispute_status IN ('open','investigating')) AS open_disputes;

-- Active Conversations View
CREATE VIEW View_Active_Conversations AS
SELECT 
    c.conversation_ID,
    c.conversation_type,
    c.last_message_at,
    cp.account_ID,
    cp.unread_count,
    (SELECT message_text FROM Messages WHERE conversation_ID = c.conversation_ID ORDER BY created_at DESC LIMIT 1) AS last_message,
    (SELECT sender_account_ID FROM Messages WHERE conversation_ID = c.conversation_ID ORDER BY created_at DESC LIMIT 1) AS last_sender_ID
FROM Conversations c
JOIN Conversation_Participants cp ON c.conversation_ID = cp.conversation_ID
WHERE cp.is_active = 1;

-- Guide Performance View
CREATE VIEW View_Guide_Performance AS
SELECT 
    g.guide_ID,
    g.account_ID,
    ni.name_first,
    ni.name_last,
    ai.account_rating_score,
    ai.account_rating_count,
    g.total_tours_completed,
    g.total_earnings,
    g.cancellation_rate,
    g.acceptance_rate,
    (SELECT COUNT(*) FROM Booking b WHERE b.tourpackage_ID IN (SELECT tourpackage_ID FROM Tour_Package WHERE guide_ID = g.guide_ID) AND b.booking_status = 'Completed') AS completed_bookings,
    (SELECT COUNT(*) FROM Booking b WHERE b.tourpackage_ID IN (SELECT tourpackage_ID FROM Tour_Package WHERE guide_ID = g.guide_ID) AND b.booking_status LIKE 'Cancelled%') AS cancelled_bookings
FROM Guide g
JOIN Account_Info ai ON g.account_ID = ai.account_ID
JOIN User_Login ul ON ai.user_ID = ul.user_ID
JOIN Person p ON ul.person_ID = p.person_ID
JOIN Name_Info ni ON p.name_ID = ni.name_ID;

-- Popular Packages View
CREATE VIEW View_Popular_Packages AS
SELECT 
    tp.tourpackage_ID,
    tp.tourpackage_name,
    tp.average_rating,
    tp.view_count,
    tp.booking_count,
    g.guide_ID,
    ni.name_first AS guide_first_name,
    ni.name_last AS guide_last_name,
    c.city_name AS meeting_city
FROM Tour_Package tp
JOIN Guide g ON tp.guide_ID = g.guide_ID
JOIN Account_Info ai ON g.account_ID = ai.account_ID
JOIN User_Login ul ON ai.user_ID = ul.user_ID
JOIN Person p ON ul.person_ID = p.person_ID
JOIN Name_Info ni ON p.name_ID = ni.name_ID
LEFT JOIN City c ON tp.meeting_point_city_ID = c.city_ID
WHERE tp.tourpackage_status = 'Active'
ORDER BY tp.booking_count DESC, tp.average_rating DESC;
