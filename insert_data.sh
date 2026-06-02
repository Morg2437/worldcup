#!/bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi
# Do not change code above this line. Use the PSQL variable above to query your database.

# Clear out existing data so re-running the script does not cause duplicate errors.
echo $($PSQL "TRUNCATE games, teams RESTART IDENTITY;")

# Read games.csv line by line, splitting by commas.
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # Skip the CSV header row.
  if [[ $YEAR != "year" ]]
  then
    # ==========================================
    # 1. HANDLE THE WINNER TEAM
    # ==========================================
    # Get team_id for the winner
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")
    
# If not found, insert it.
    if [[ -z $WINNER_ID ]]
    then
      # Capture the execution result into a variable to keep Bash happy
      INSERT_WINNER_RESULT=$($PSQL "INSERT INTO teams(name) VALUES ('$WINNER');")
      
      # Fetch the brand new ID after inserting
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")
    fi

    # ==========================================
    # 2. HANDLE THE OPPONENT TEAM
    # ==========================================
    # Look in the notebook for the opponent's name
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")

    if [[ -z $OPPONENT_ID ]] 
    then
      # Make sure it has the variable assignment at the front:
      INSERT_OPPONENT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT');")
      
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")
    fi
    
    # ==========================================
    # 3. INSERT THE GAME DATA
    # ==========================================
    # Now we have both team IDs and the goals, we can log the match.
    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS);")

  fi # <-- Closed the outer header-check IF
done