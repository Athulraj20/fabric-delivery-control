CREATE TABLE scans (
  scan_id INT NOT NULL, parcel INT NOT NULL, depot VARCHAR(20) NOT NULL,
  due_min INT NOT NULL, event_min INT NOT NULL, state VARCHAR(16) NOT NULL
);
INSERT INTO scans VALUES
(1,1,'Kochi',45,10,'moving'),
(2,1,'Kochi',45,45,'delivered'),
(3,2,'Kochi',60,61,'delivered'),
(4,3,'Kochi',70,15,'moving'),
(5,3,'Kochi',70,105,'delivered'),
(6,4,'Pune',30,22,'delivered'),
(7,5,'Pune',50,30,'delivered'),
(8,6,'Pune',90,22,'moving');
