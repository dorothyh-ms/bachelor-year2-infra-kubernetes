import express, { Request, Response } from "express"; 
import cors from 'cors';

const app = express();

app.use(cors<Request>({
}));

const PORT = 8090;

const instructors = [
    { id: 1, firstName: 'Antoon', lastName: "Stessels", subject: 'Company 4' },
    { id: 2, firstName: 'Dieter', lastName: "de Leeuw",  subject: 'Company 4' },
    { id: 3, firstName: 'Antonio', lastName: "Mini",  subject: 'Infrastructure 3' },
    { id: 4, firstName: 'Guy', lastName: "Crets",  subject: 'Infrastructure 3' },
];


function init() {

	app.get("/", (req: Request, res: Response) => {
		res.status(200).json({
			message: "Working index route",
		});
	});
	
	app.get("/instructors", (req: Request, res: Response) => {
		res.status(200).json(instructors);
	});
	
	app.listen(PORT, () => {
		console.log(`server is running on port ${PORT}`);
	})

}

init();
