-- Run before importing the CSV. Use pgAdmin's Import/Export Data dialog.
CREATE TABLE IF NOT EXISTS campaign_daily_simulated (
    date date NOT NULL,
    channel_id integer NOT NULL,
    channel text NOT NULL,
    campaign_id integer NOT NULL,
    campaign text NOT NULL,
    impressions integer NOT NULL CHECK (impressions >= 0),
    clicks integer NOT NULL CHECK (clicks BETWEEN 0 AND impressions),
    signups integer NOT NULL CHECK (signups BETWEEN 0 AND clicks),
    spend_inr numeric(12, 2) NOT NULL CHECK (spend_inr >= 0),
    data_status text NOT NULL CHECK (data_status = 'Simulated'),
    PRIMARY KEY (date, channel_id, campaign_id)
);
