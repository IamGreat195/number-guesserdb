#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

INPUT_NAME(){
  echo "Enter your username:"
  read NAME
  n=${#NAME}

  # Use a while loop for name validation instead of re-calling the function
  while [[ $n -gt 22 || $n -eq 0 ]]
  do
    echo "Enter your username:"
    read NAME
    n=${#NAME}
  done

  # Database check
  USER_NAME=$($PSQL "SELECT name FROM games WHERE name='$NAME'")
  
  if [[ -n $USER_NAME ]] 
  then
    GAMES_PLAYED=$($PSQL "SELECT games_played FROM games WHERE name='$USER_NAME'")
    BEST_GAME=$($PSQL "SELECT best FROM games WHERE name='$USER_NAME'")
    echo "Welcome back, $USER_NAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  else
    USER_NAME=$NAME
    echo -e "\nWelcome, $USER_NAME! It looks like this is your first time here."
  fi

  START_GAME "$USER_NAME"
}

START_GAME(){
  USER_NAME=$1
  CORRECT_ANSWER=$(( RANDOM % 1000 + 1 ))
  GUESS_COUNT=0
  
  echo "Guess the secret number between 1 and 1000:"
  
  # The Game Loop
  while true
  do
    read USER_GUESS
    
    # 1. Validate Integer
    if [[ ! $USER_GUESS =~ ^[0-9]+$ ]]
    then
      echo "That is not an integer, guess again:"
      continue # Skip to the start of the loop
    fi

    # 2. Increment guess count only after valid input
    (( GUESS_COUNT++ ))

    # 3. Check Answer
    if [[ $USER_GUESS -eq $CORRECT_ANSWER ]]
    then
      echo "You guessed it in $GUESS_COUNT tries. The secret number was $CORRECT_ANSWER. Nice job!"
      SAVE_DATA "$USER_NAME" "$GUESS_COUNT"
      break # Exit the loop and end the game
    elif [[ $USER_GUESS -gt $CORRECT_ANSWER ]]
    then
      echo "It's lower than that, guess again:"
    else
      echo "It's higher than that, guess again:"
    fi
  done
}

SAVE_DATA() {
  USER_NAME=$1 
  GUESS_COUNT=$2

  # Check if user exists
  EXISTING_USER=$($PSQL "SELECT name FROM games WHERE name='$USER_NAME'")
  
  if [[ -z $EXISTING_USER ]]
  then
    # New User: Insert initial stats
    INSERT_RESULT=$($PSQL "INSERT INTO games(name, games_played, best) VALUES('$USER_NAME', 1, $GUESS_COUNT)")
  else
    # Existing User: Update games played and check for new best score
    UPDATE_GAMES=$($PSQL "UPDATE games SET games_played = games_played + 1 WHERE name='$USER_NAME'")
    
    CURRENT_BEST=$($PSQL "SELECT best FROM games WHERE name='$USER_NAME'")
    if [[ $GUESS_COUNT -lt $CURRENT_BEST ]]
    then
      UPDATE_BEST=$($PSQL "UPDATE games SET best = $GUESS_COUNT WHERE name='$USER_NAME'")
    fi
  fi
}

INPUT_NAME
