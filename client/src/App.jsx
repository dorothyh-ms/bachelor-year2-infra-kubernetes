import { useState, useEffect, useRef } from 'react'



function App() {

  const [data, setData] = useState();

  const [instructors, setInstructors] = useState();

  const [instructorsLoading, setInstructorsLoading] = useState(false);

  const [submitLoading, setSubmitLoading] = useState(false);

  const firstNameRef = useRef();

  const lastNameRef = useRef();

  const subjectRef = useRef();






  const fetchInstructors = async () => {
    setInstructorsLoading(true);
    try {
      const response = await fetch("https://api.infra3/instructors");
      const responseData = await response.json();
      setInstructors(responseData);
    } catch (error) {
      console.error(error);
    } finally {
      setInstructorsLoading(false);
    }
  }


  useEffect(() => {
    fetchInstructors();
  }, []);





  return (

    <div className='h-screen w-screen flex flex-col pt-4 px-4'>
      <div className="navbar rounded-full shadow-lg bg-white">
        <div className="navbar-start">
          <a className="btn btn-ghost text-xl">ACS 2 Instructors Manager</a></div>
        <div className="navbar-end pr-8">
          <span>Hi, {import.meta.env.VITE_NAME}!</span>
        </div>
      </div>


      <div className='flex flex-col h-full gap-8 xl:w-1/2 w-3/4 mx-auto mt-12'>


        <h1 className='ml-4 text-xl'>ACS 2 Instructors List</h1>

        <div className="overflow-x-auto p-4 rounded-md bg-white shadow-md">

          <table className="table">

            <thead>

              <tr>

                <th>First name</th>

                <th>Last name</th>

                <th>Subject</th>

              </tr>

            </thead>

            <tbody>

              {

                !instructorsLoading && instructors &&

                instructors.map((instructor) => <tr>

                  <td>{instructor.firstName}</td>

                  <td>{instructor.lastName}</td>

                  <td>{instructor.subject}</td>

                </tr>

                )

              }
            </tbody>
          </table>
        </div>
        <div className='rounded-md p-6 flex flex-col bg-white gap-4 items-start xl:w-1/2'>
          <h1 className='text-lg'>Add an instructor</h1>
          <input type="text"
            ref={firstNameRef}
            placeholder="First name" className="input input-primary bg-white input-bordered w-full " />
          <input type="text"
            ref={lastNameRef}
            placeholder="Last name" className="input input-primary bg-white input-bordered w-full" />
          <select
            ref={subjectRef}
            className="select select-primary bg-white w-full ">
            <option disabled selected>Subject</option>
            <option>Company 4</option>
            <option>Infrastructure 3</option>
            <option>Programming 5</option>
            <option>Data and AI 5</option>
          </select>
          <button
            disabled={submitLoading}
            onClick={async () => {
              setSubmitLoading(true)
              try {
              	const newInstructor = {
                    firstName: firstNameRef.current.value,
                    lastName: lastNameRef.current.value,
                    subject: subjectRef.current.value
                  }
                const postResponse = await fetch("https://api.infra3/instructors", {

                  method: "POST", 
                  headers: {
                    "Content-Type": "application/json",
                  },
                  body: JSON.stringify(newInstructor),
                }
                )
                setInstructors((prev) => [...prev, newInstructor])

              } catch (error) {
                console.error(error)
              } finally {
                setSubmitLoading(false)
              }
            }}
            className='btn btn-primary text-primary-content'
            >Submit</button>
        </div>
      </div>
    </div>

  )
}



export default App
