
-- Q7 -> 7. Δημιουργία SQL Ερωτημάτων:
--1. Πόσα καταλύματα υπάρχουν;

SELECT COUNT(*)
FROM listings;

--2. Πόσες αξιολογήσεις έχουν γίνει;

SELECT COUNT(*)
FROM reviews;

--3. Πόσες κρατήσεις έχουν γίνει (Πρέπει το available να είναι ίσο με ‘f’) *(ΠΟΣΕΣ ΜΕΡΕΣ ΔΕΝ ΕΙΝΑΙ ΔΙΑΘΕΣΙΜΟ)

SELECT COUNT(*) AS total_bookings
FROM calendar
WHERE available = '0';

--4. Πόσοι μοναδικοί οικοδεσπότες υπάρχουν;

SELECT COUNT(DISTINCT host_id) AS num
FROM listings;

--5. Ποιες είναι οι μοναδικές περιοχές που προσφέρονται τα καταλύματα;

SELECT DISTINCT neighbourhood_cleansed
FROM listings;

--6. Ποιο είναι το ποσοστό καταλυμάτων ανά περιοχή; (Hint: πολλαπλασιάστε με το 100.0 και διαιρέστε με το (select count(*) from listings – Παρατηρήστε τι γίνεται αν βγάλετε το *100.0, καθώς και δείτε ένα δείγμα από την σημασία των subqueries)

SELECT 
    neighbourhood_cleansed,
    100.0 * COUNT(*) / (SELECT COUNT(*) FROM listings) AS percentage
FROM listings
GROUP BY neighbourhood_cleansed;

--7. Ποιος τύπος οικοδεσπότη (superhost/nonsuperhost) έχει τα περισσότερα καταλύματα;

SELECT TOP(1) host_is_superhost, COUNT(*)
FROM listings
WHERE host_is_superhost IS NOT NULL
GROUP BY host_is_superhost;

--8. Πόσα καταλύματα έχει ο κάθε οικοδεσπότης (να φέρετε το όνομά του)

SELECT host_id, host_name, COUNT(*) AS plithos
FROM listings
GROUP BY host_id, host_name;

--9. Αντλήστε τα καταλύματα των οποίων η περιοχή που βρίσκονται ξεκινά από Π

SELECT id 
FROM listings 
WHERE neighbourhood_cleansed LIKE 'Π%';

--10. Αντλήστε τα καταλύματα των οποίων η τιμή είναι μεταξύ 0 και 100

SELECT 
    id,
    TRY_CONVERT(FLOAT, price) AS price_num
FROM listings
WHERE TRY_CONVERT(FLOAT, price) BETWEEN 0 AND 100;

--11. Ποια καταλύματα δεν έχουν καμία αξιολόγηση; (Hint: Για να βρείτε όλα τα καταλύματα που έχουν αξιολογήσεις select distinct listing_id from reviews)

SELECT DISTINCT id
FROM listings
EXCEPT
SELECT DISTINCT listing_id
FROM reviews;

--12. Πόσοι οικοδεσπότες έχουν φωτογραφία προφίλ;

SELECT COUNT(*)
FROM listings
WHERE host_has_profile_pic = '1';

--13. Ποια είναι η μέση τιμή ανά περιοχή (neighborhood);

SELECT neighbourhood_cleansed,
       AVG(TRY_CONVERT(FLOAT, REPLACE(price,'$',''))) AS avg_price
FROM listings
GROUP BY neighbourhood_cleansed;

--14. Ποιος τύπος property έχει την μεγαλύτερη μέση τιμή; (Κρατήστε ακριβώς τον πρώτο)

SELECT TOP(1) property_type, AVG(TRY_CONVERT(FLOAT, REPLACE(price,'$',''))) AS avg_price
FROM listings
GROUP BY property_type
ORDER BY avg_price DESC;

--15. Ποιες περιοχές έχουν μέση τιμή μεγαλύτερη από 200 ευρώ ανά βραδιά;

SELECT neighbourhood_cleansed,
       AVG(TRY_CONVERT(FLOAT, REPLACE(price,'$',''))) AS avg_price
FROM listings
GROUP BY neighbourhood_cleansed
HAVING AVG(TRY_CONVERT(FLOAT, REPLACE(price,'$',''))) > 200;

--16. Πόσες κρατήσεις έχουν γίνει ανά τύπο property; (Για να έχει γίνει κράτηση ένα κατάλυμα, πρέπει να έχει τουλάχιστον μια εγγραφή στον calendar με available = 0)

SELECT property_type, COUNT(*) AS num
FROM listings
JOIN calendar
ON listings.id = calendar.listing_id
WHERE available = '0'
GROUP BY property_type;

--17. Ποιος είναι ο τύπος δωματίου με τις περισσότερες αξιολογήσεις;

SELECT TOP 1 listings.property_type, COUNT(*) AS num
FROM reviews
JOIN listings
    ON reviews.listing_id = listings.id
GROUP BY listings.property_type
ORDER BY num DESC;

--18. Εμφανίστε την ονομασία ενός καταλύματος, την ονομασία του οικοδεσπότη, την τιμή, το πλήθος αξιολογήσεων, το πλήθος κρατήσεων (Optional)

SELECT 
    listings.name,
    listings.host_name,
    listings.price,
    COUNT(reviews.id) AS num_reviews,
    COUNT(DISTINCT CASE WHEN calendar.available = '0' THEN calendar.date END) AS num_bookings
FROM listings
LEFT JOIN reviews
    ON listings.id = reviews.listing_id
LEFT JOIN calendar
    ON listings.id = calendar.listing_id
GROUP BY 
    listings.name, listings.host_name, listings.price;