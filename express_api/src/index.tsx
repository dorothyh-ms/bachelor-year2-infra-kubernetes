import express, { Request, Response } from "express"; 
import cors from 'cors';


const app = express();


app.use(cors<Request>({
}));
app.use(express.json());

const PORT = 8090;

type Instructor = {
	id: number | undefined;
	firstName: string | undefined;
	lastName: string | undefined;
	subject: string | undefined;
}

const instructors: Instructor[] = [];

instructors.push({
    id: 0,
    firstName: 'Antoon',
    lastName: 'Stessels',
    subject: 'Company 4'
});

instructors.push({
    id: 1,
    firstName: 'Dieter',
    lastName: 'de Leeuw',
    subject: 'Company 4'
});

instructors.push({
    id: 2,
    firstName: 'Toni',
    lastName: 'Mini',
    subject: 'Infrastructure 3'
});


instructors.push({
    id: 3,
    firstName: 'Guy',
    lastName: 'Crets',
    subject: 'Infrastructure 3'
});


function init() {

	app.get("/", (req: Request, res: Response) => {
		res.status(200).json({
			message: "Working index route",
		});
	});
	
	app.get("/instructors", (req: Request, res: Response) => {
		res.status(200).json(instructors);
	});
	
    	app.post("/instructors", (req: Request, res: Response) => {
    		console.log("New instructor:", req.body)
		const newInstructor : Instructor = {
			id: instructors.length, 
			firstName: req.body.firstName,
			lastName: req.body.lastName,
			subject: req.body.subject
		}

		if (newInstructor && (!newInstructor.firstName || !newInstructor.lastName || !newInstructor.subject)) {
		    return res.status(400).json({ message: "Missing required fields" });
		}

		instructors.push(newInstructor);

		res.status(201).json(newInstructor);
    	});
	
	app.listen(PORT, () => {
		console.log(`server is running on port ${PORT}`);
	})

}

init();
