CREATE TABLE metadata(key TEXT PRIMARY KEY,value TEXT NOT NULL);
CREATE INDEX by_prediction_food ON scan_predictions(food_id);
CREATE INDEX by_confirmed_food ON scan_history(confirmed_food_id);
