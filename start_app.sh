#!/bin/bash

source ./.env

# set cluster environment
export NODE_NAME=web@localhost
export COOKIE=0c60c113-9133-40e5-9dfa-7348f304cf9d
export CLUSTER=true

Help()
{
   # Display Help
   echo "Script start web node in cluster"
   echo
   echo "Syntax: start_app [-c|h|d|p|l]"
   echo "options:"
   echo "c     Clean logs"
   echo "l     Bind all interfaces (IP: 0.0.0.0)"
   echo "h     Print this Help."
   echo "w     run mix compile"
   echo
   echo "Example:"
   echo "start_app -c"
   echo "start_app -cl"
   echo "========== Have fun =========="
   echo
}

CleanLogs()
{
    echo "Clean logs"
   # Clean logs
   rm happy_tour.log*
}

Start()
{
    echo "== Start app =="
    echo "env:"
    echo "NODE_NAME: $NODE_NAME"
    echo "COOKIE: $COOKIE"
    echo "CLUSTER: $CLUSTER"
    echo
    iex --name $NODE_NAME --cookie $COOKIE -S mix phx.server
}

while getopts "hclw" option; do
   echo "option: $option"
   case $option in
      h) # display Help
         Help
         exit
         ;;
      c) # Enter a name
        CleanLogs
        ;;
      l) # Bind all interfaces
        export BIND_ALL_INTERFACES=on
        ;;
      w) # compile
         mix compile
         exit
          ;;
     \?) # Invalid option
      echo "Invalid option: -${OPTARG}." >&2
      exit 1
      ;;
   esac
done
shift $((OPTIND - 1))

# start app
Start
