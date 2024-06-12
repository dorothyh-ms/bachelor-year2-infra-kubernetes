import { useState, useEffect } from 'react'

function App() {
	const [data, setData] = useState();
	const [isLoading, setIsLoading] = useState(false);
	
	const fetchData = async () => {
		setIsLoading(true);
		try {
			const response = await fetch(import.meta.env.VITE_API_URL);
			const responseData = await response.json();
			setData(responseData);
		} catch (error) {
			console.error(error);
		} finally {
			setIsLoading(false);
		}
	}
	

	useEffect(() => {
		fetchData();
		
	}, []);


	  return (
	    <>
	      <div className="card w-96 bg-base-100 shadow-xl">
	  	<div className="card-body">
	    	<h2 className="card-title">Response from Express API in Docker container!</h2>
	    	{
	    	!isLoading && data && data.message &&
	    	<p>{data.message}</p>
	    	}
	  	</div>
		</div>
	    </>
	  )
}

export default App
