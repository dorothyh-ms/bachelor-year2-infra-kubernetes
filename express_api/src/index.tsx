import express, { Request, Response } from "express"; 
import cors from 'cors';

const app = express();

app.use(cors<Request>({
}));

const PORT = 8090;

function init() {

	app.get("/", (req: Request, res: Response) => {
		res.status(200).json({
			message: "Working index route",
		});
	});
	
	app.listen(PORT, () => {
		console.log(`server is running on port ${PORT}`);
	})

}

init();
