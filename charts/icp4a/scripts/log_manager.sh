#!/bin/bash

echo "Variable 'DELETE_INTERVAL_SECONDS' set to '$DELETE_INTERVAL_SECONDS'"
echo "Variable 'DELETE_AFTER_SECONDS' set to '$DELETE_AFTER_SECONDS'"

file_exceeds_age() {
    # $1: file path
    # $2: max age
    MTIME=$(stat -c %Y $1)
    if [ $? -eq 0 ]; then 
        CTIME=$(date +%s)
        AGE=$(( CTIME - MTIME ))
        if [ $AGE -ge $2 ]; then
            echo 1
        else
            echo 0
        fi
    else
        echo 0
        # If stat fails, the file most likely does not exist (anymore).
    fi
}

get_pods() {
    PODS=$(kubectl get pods -o=jsonpath='{.items[*].metadata.name}')
    if [ $? -eq 0 ]; then
        echo "$PODS"  | tr ' ' '\n'
    else
        echo "Error obtaining list of existent pods."
        echo "kubectl output: $PODS"
        echo "Exit 1."
        exit 1
    fi
}

pod_exists() {
    # $1: pod list
    # $2: pod name
    echo $1 | grep $2 &> /dev/null
    echo $?
}

delete_old_pod_dirs() {
    # $1: path
    
    ROOT_DIR=$1
    EXISTENT_PODS=$(get_pods)
    POD_DIRS=$(find $ROOT_DIR -mindepth 1 -type d -regextype posix-extended -regex '^.*[a-z0-9]{1,}-[a-z0-9]{1,}$')
    # Regex matches directories like Pod names, i.e. 'myadore-cpe-deploy-745d9b6dd4-25jpl'
    # '-mindepth 1' excludes the parent directory itself
    
    DELETION_COUNT=0
    echo "$POD_DIRS"
    for DEL_DIR in $POD_DIRS; do
        echo "Checking deletion candidate: '$DEL_DIR'"
        export DIR_BASENAME=$(basename $DEL_DIR)
        export DELETE_DIR=1
        if [ $(pod_exists "$EXISTENT_PODS" "$DIR_BASENAME") -eq 0 ]; then
            echo "Directory '$DEL_DIR' has an active pod with same name. Skip deletion attempt."
            export DELETE_DIR=0
        else
            FILES_IN_DIR=$(find $DEL_DIR)
            for FILE in $FILES_IN_DIR; do
                if [ $(file_exceeds_age $FILE $DELETE_AFTER_SECONDS) -eq 0 ]; then
                    echo "A file is found with an age less than $DELETE_AFTER_SECONDS seconds in '$DEL_DIR'. Skip deletion attempt."
                    export DELETE_DIR=0
                    break
                fi
            done
            if [ $DELETE_DIR -eq 1 ]; then
                echo "Delete: '$DEL_DIR'"
                rm -rf $DEL_DIR
                if [ $? -ne 0 ]; then 
                    echo "    Deletion of directory '$DEL_DIR' failed, most likely as directory is in use by a living Pod."
                    exit 1
                    # Deletions can only take place for orphaned folders, whose associated Pod does not live anymore.
                else
                    echo "Successfully deleted directory '$DEL_DIR'."
                    export DELETION_COUNT=$(( COUNT++ ))
                fi
            fi
        fi
    done
    echo "Deleted $DELETION_COUNT Pod directories in '$ROOT_DIR'."
}

while true; do

    START_TS=$(date +%s)
    START_TS_FORMATTED=$(date -d @${START_TS} +'%Y-%m-%d %H:%M:%S')
    echo "Starting deletion cycle at: $START_TS_FORMATTED"

    # All relevant log volumes for enabled components are mounted to '/logs/<pvc-name>'
    for VOL_DIR in /logs/*; do
        echo "Clean up log volume: '$VOL_DIR'"
        delete_old_pod_dirs $VOL_DIR
    done

    FINISH_TS=$(date +%s)
    NEXT_TS=$((FINISH_TS+DELETE_INTERVAL_SECONDS))
    FINISH_TS_FORMATTED=$(date -d @${FINISH_TS} +'%Y-%m-%d %H:%M:%S')
    NEXT_TS_FORMATTED=$(date -d @${NEXT_TS} +'%Y-%m-%d %H:%M:%S')

    echo "Finished deletion cycle at $FINISH_TS_FORMATTED"
    echo "Next deletion cycle in $DELETE_INTERVAL_SECONDS seconds at $NEXT_TS_FORMATTED"
    sleep $DELETE_INTERVAL_SECONDS

done
