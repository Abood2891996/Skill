--!strict
-- Taxi riders. After pickup, the rider talks; how you answer changes the tip.
-- Tips multiply the fare. There's no "wrong" answer that costs money below the base fare.
return {
	{
		id = "rider_nervous_groom",
		name = "Theo",
		line = "My wedding starts in ten minutes and I've lost my shoe. Don't ask.",
		options = {
			{
				text = "Floor it - we'll make it!",
				tip = 1.4,
				reply = "THANK YOU. You're invited. Bring cake.",
			},
			{ text = "Breathe. Socks are a look.", tip = 1.2, reply = "...You know what? You're right." },
			{ text = "Should've planned better.", tip = 1.0, reply = "Wow. Okay. Just drive." },
		},
	},
	{
		id = "rider_old_engineer",
		name = "Mrs. Albescu",
		line = "I worked at the Vale Foundry forty years. The Spire used to glow so bright you could read by it.",
		options = {
			{
				text = "Tell me about Iris Vale.",
				tip = 1.3,
				reply = "She tipped well too. Here - in her honour.",
			},
			{
				text = "Maybe it'll glow again.",
				tip = 1.25,
				reply = "From your lips to the Lumen Heart, dear.",
			},
			{ text = "Times change.", tip = 1.0, reply = "They do. Not always for the better." },
		},
	},
	{
		id = "rider_influencer",
		name = "Skye",
		line = "Can you take the scenic route? I need content. Like, a LOT of content.",
		options = {
			{
				text = "The Coral Coast at sunset is unbeatable.",
				tip = 1.35,
				reply = "OMG you're tagged. You're famous now.",
			},
			{ text = "Meter's running, but sure.", tip = 1.1, reply = "Fair. Iconic, even." },
			{ text = "Straight there, sorry.", tip = 1.0, reply = "Ugh. Fine. Boring but fine." },
		},
	},
	{
		id = "rider_dex_fan",
		name = "Kai",
		line = "Is it true someone beat Foundry Run at the Pixel Palace? That's impossible.",
		options = {
			{
				text = "Might've been me.",
				tip = 1.3,
				reply = "No WAY. Can I have your autograph? Here, take this.",
			},
			{ text = "Practice makes perfect.", tip = 1.15, reply = "I've practiced for nine years..." },
			{ text = "Never heard of it.", tip = 1.0, reply = "Where have you BEEN?" },
		},
	},
	{
		id = "rider_ashgrove_aide",
		name = "Mr. Pemberton",
		line = "I work for the Ashgroves. Discretion is... appreciated.",
		options = {
			{
				text = "I see nothing. I hear nothing.",
				tip = 1.4,
				reply = "Excellent. Mr. Ashgrove rewards loyalty.",
			},
			{ text = "Juno Park would love to chat with you.", tip = 1.0, reply = "...Please just drive." },
			{ text = "Sure thing.", tip = 1.15, reply = "Mm." },
		},
	},
	{
		id = "rider_tourist",
		name = "Ingrid",
		line = "First time in Halcyon! What should I see?",
		options = {
			{ text = "The Halo Wheel at night.", tip = 1.3, reply = "Writing it down! Thank you!" },
			{ text = "Crest Lookout - bring a camera.", tip = 1.3, reply = "Perfect, I love a view." },
			{ text = "The inside of this cab.", tip = 1.05, reply = "Ha! Fair enough." },
		},
	},
	{
		id = "rider_firefighter",
		name = "Off-duty Firefighter Ray",
		line = "Long shift. Three fires in Ironworks. Station 9 is short-handed again.",
		options = {
			{
				text = "I'll pick up some shifts.",
				tip = 1.35,
				reply = "Chief Ama will love you. Ride's on me - plus extra.",
			},
			{ text = "Rest up, hero.", tip = 1.2, reply = "Appreciate it, friend." },
			{ text = "Sounds rough.", tip = 1.05, reply = "It is." },
		},
	},
	{
		id = "rider_kid_chess",
		name = "Little Ada (and her dad)",
		line = "I'm going to the chess finals! Do you play chess?",
		options = {
			{
				text = "Knights before bishops. Good luck!",
				tip = 1.35,
				reply = "Dad! The driver knows openings!",
			},
			{ text = "You've got this, champ.", tip = 1.25, reply = "Thank you! Dad, tip extra!" },
			{ text = "Not really.", tip = 1.05, reply = "That's okay. It's never too late!" },
		},
	},
}
