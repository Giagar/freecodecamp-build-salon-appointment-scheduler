#! /bin/bash
PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"
TAKE_AN_APPOINTMENT() {
  SERVICE_ID=$1
  CUSTOMER_PHONE=$2

  CUSTOMER=$($PSQL "select customer_id, name from customers where phone='$CUSTOMER_PHONE';")
  IFS="|" read CUSTOMER_ID CUSTOMER_NAME  <<< "$CUSTOMER"
  if [[ -z $CUSTOMER_NAME ]]
  then
    echo "Sorry, something went wrong, try again"
    GET_CUSTOMER_DATA $SERVICE_ID
  fi

  SERVICE_NAME=$($PSQL "select name from services where service_id=$SERVICE_ID;")

  echo "What time would you like your cut, $CUSTOMER_NAME?"
  read SERVICE_TIME
  SAVE_APPOINTMENT_RESULT=$($PSQL "insert into appointments (time, customer_id, service_id) values ('$SERVICE_TIME', $CUSTOMER_ID, $SERVICE_ID);")
  if [[ $SAVE_APPOINTMENT_RESULT != "INSERT 0 1" ]]
  then
    echo "Something went wrong saving your appointment, let's try again!"
    TAKE_AN_APPOINTMENT $SERVICE_ID $CUSTOMER_PHONE
    else
    echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
  fi
}

GET_CUSTOMER_DATA() {
  SERVICE_ID=$1
  
  echo -e "What's your phone number?"
  read CUSTOMER_PHONE
  CUSTOMER_RESULT=$($PSQL "select customer_id from customers where phone='$CUSTOMER_PHONE'")
  if [[ -z $CUSTOMER_RESULT ]]
  then
    echo "I don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME
    CREATE_CUSTOMER_RESULT=$($PSQL "insert into customers (name, phone) values ('$CUSTOMER_NAME', '$CUSTOMER_PHONE');")
    if [[ $CREATE_CUSTOMER_RESULT != "INSERT 0 1" ]]
    then
      echo "Something went wrong saving your profile"
      MAIN_MENU
    else
      TAKE_AN_APPOINTMENT $SERVICE_ID "$CUSTOMER_PHONE"
    fi
  else
    TAKE_AN_APPOINTMENT $SERVICE_ID "$CUSTOMER_PHONE"
  fi
}

MAIN_MENU() {
  SERVICES=$($PSQL "select * from services;")
  echo "$SERVICES" | while IFS="|" read SERVICE_ID NAME
  do
    echo -e "$SERVICE_ID) $NAME"
  done

  read SERVICE_ID_SELECTED
  if [[ ! "${SERVICES[@]}" =~ "$SERVICE_ID_SELECTED" ]]
  then
    echo -e "I could not find that service. What would you like today?\n"
    MAIN_MENU
  else
    GET_CUSTOMER_DATA $SERVICE_ID_SELECTED
  fi

}

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "\nWelcome to My Salon, how can I help you?"
MAIN_MENU


