resource "aws_dynamodb_table" "decks" {
  name         = "studybuddy-decks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "user_id"
  range_key    = "deck_id"

  attribute {
    name = "user_id"
    type = "S"
  }

  attribute {
    name = "deck_id"
    type = "S"
  }
}