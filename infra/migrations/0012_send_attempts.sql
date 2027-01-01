-- attempted_at: brevet kan ha lämnat servern. Sätts precis före leverans och tas
-- bort bara när det är säkert att inget levererades.
ALTER TABLE send_job_recipients ADD COLUMN attempted_at INTEGER;
-- Antal som kan ha nåtts, sparat när ett utskick tas bort och raderna försvinner.
ALTER TABLE send_jobs ADD COLUMN reached_count INTEGER NOT NULL DEFAULT 0;
-- Loggen söks per mottagare när det avgörs om brevet redan har gått iväg.
CREATE INDEX idx_send_log_job_recipient
  ON send_log(send_job_id, recipient_email COLLATE NOCASE, status);
-- Avbrutna rader vars brev enligt loggen gick iväg, men vars uppdatering uteblev.
UPDATE send_job_recipients SET status = 'ok', error = NULL
 WHERE status = 'cancelled' AND (send_job_id, recipient_email) IN
   (SELECT send_job_id, recipient_email FROM send_log WHERE status = 'ok');
UPDATE send_jobs SET sent_count = (SELECT COUNT(*) FROM send_job_recipients r
   WHERE r.send_job_id = send_jobs.id AND r.status = 'ok')
 WHERE status = 'cancelled'
   AND id IN (SELECT send_job_id FROM send_job_recipients);
