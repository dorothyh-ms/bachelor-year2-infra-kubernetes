
#------------------------------------------------------------------------------
#- Name		: create_client_image.sh
#- Author	: Dorothy Modrall Sperling
#- Alias	: -
#- Descr	: Builds, tags, and pushes an image of an React browser application to a docker repository
#- Usage	: Takes one mandatory positional argument: a public docker repository to which you have push rights. 
#- Example commandline : 
#	> ./create_client_image.sh doratheexpl0rer
#------------------------------------------------------------------------------

# Help message
if [ "$1" = "--help" ]; then
	echo "
	$0 : Builds, tags, and pushes an image of an React application to a docker repository. Requires 1 argument: the name of public docker repository to which you have push rights
	 
	Example commandline usage : 
	> ./create_client_image.sh doratheexpl0rer
	"
	exit 0
fi

error_log=./error_log
>$error_log
cd client



# Check dependencies
if ! command -v docker &> /dev/null; then
    echo "ERROR: Please install docker and log in to run this script"
    exit 1
fi


if [ $# -eq 0 ]
	then
	echo "ERROR: Please supply the name of a repository to which to push the client image"
	exit 1
else 
	repository=$1
fi

echo "Building image..."
docker build -t vite_client . >/dev/null 2>>$error_log

echo "Tagging image..."
docker tag vite_client:latest $repository/vite_client:latest >/dev/null 2>>$error_log

echo "Pushing image to repository: $repository ..."
docker push $repository/vite_client:latest >/dev/null 2>>$error_log
