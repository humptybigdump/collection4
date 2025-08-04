
class Nonogram:
	def __init__(self, inputStr):
		size, descr = inputStr.split(":")
		self.width, self.height = map(int,size.split(","))
		vals = descr.split(";")
		rowVals = vals[:self.height]
		colVals = vals[self.height:]
		self.rows = []
		self.cols = []
		for r in rowVals:
			self.rows.append(list(map(int,r.split(","))))
		for c in colVals[:-1]:
			self.cols.append(list(map(int,c.split(","))))
		self.offset = 1+self.width*self.height
		self.clauses = []
	
	def getVar(self):
		v = self.offset
		self.offset+=1
		return v
	
	def cellColor(self, x, y):
		assert(0<=x and x < self.width)
		assert(0<=y and y < self.height)
		return 1 + y*self.width + x
	
	def encodeRowSingle(self, r, offset, count):
		if not (self.width-count>=offset):
			print("c %d,%d,%s"%(r, offset, str(count)))
			print("sol:UNSAT")
			exit()
		p = self.getVar()
		if self.width-count==offset:
			for x in range(offset,self.width):
				self.clauses.append([-p,self.cellColor(x,r)])
		elif count==0:
			for x in range(offset,self.width):
				self.clauses.append([-p,-self.cellColor(x,r)])
		else:
			mainC = [-p]
			for pos in range(offset, self.width-count+1):
				curP = self.getVar()
				mainC.append(curP)
				for x in range(offset, self.width):
					if x < pos or x >= pos+count:
						self.clauses.append([-curP,-self.cellColor(x,r)])
					else:
						self.clauses.append([-curP,self.cellColor(x,r)])
			self.clauses.append(mainC)
		return p
	
	def encodeRowMulti(self, r, offset, counts):
		if len(counts)==1:
			return self.encodeRowSingle(r,offset,counts[0])
		curCount = counts[0]
		otherCounts = sum(counts[1:])
		minGaps = len(counts[1:])
		if not (self.width-curCount-otherCounts-minGaps>=offset):
			print("c %d,%d,%s"%(r, offset, str(counts)))
			print("sol:UNSAT")
			exit()
		p = self.getVar()
		if self.width-curCount-otherCounts-minGaps==offset:
			for x in range(offset,offset+curCount):
				self.clauses.append([-p,self.cellColor(x,r)])
			self.clauses.append([-p,-self.cellColor(offset+curCount,r)])
			self.clauses.append([-p,self.encodeRowMulti(r,offset+curCount+1,counts[1:])])
		else:
			mainC = [-p]
			for pos in range(offset, self.width-curCount-otherCounts-minGaps+1):
				curP = self.getVar()
				mainC.append(curP)
				for x in range(offset,pos+curCount):
					if x < pos:
						self.clauses.append([-curP, -self.cellColor(x,r)])
					else:
						self.clauses.append([-curP, self.cellColor(x,r)])
				self.clauses.append([-curP, -self.cellColor(pos+curCount,r)])
				self.clauses.append([-curP, self.encodeRowMulti(r,pos+curCount+1,counts[1:])])
			self.clauses.append(mainC)
		return p

	def encodeColSingle(self, r, offset, count):
		if not (self.height-count>=offset):
			print("c %d,%d,%s"%(r, offset, str(count)))
			print("sol:UNSAT")
			exit()
		p = self.getVar()
		if self.height-count==offset:
			for y in range(offset,self.height):
				self.clauses.append([-p,self.cellColor(r,y)])
		elif count==0:
			for y in range(offset,self.height):
				self.clauses.append([-p,-self.cellColor(r,y)])
		else:
			mainC = [-p]
			for pos in range(offset, self.height-count+1):
				curP = self.getVar()
				mainC.append(curP)
				for y in range(offset, self.height):
					if y < pos or y >= pos+count:
						self.clauses.append([-curP,-self.cellColor(r,y)])
					else:
						self.clauses.append([-curP,self.cellColor(r,y)])
			self.clauses.append(mainC)
		return p

	def encodeColMulti(self, r, offset, counts):
		if len(counts)==1:
			return self.encodeColSingle(r,offset,counts[0])
		curCount = counts[0]
		otherCounts = sum(counts[1:])
		minGaps = len(counts[1:])
		if not (self.height-curCount-otherCounts-minGaps>=offset):
			print("c %d,%d,%s"%(r, offset, str(counts)))
			print("sol:UNSAT")
			exit()
		p = self.getVar()
		if self.height-curCount-otherCounts-minGaps==offset:
			for y in range(offset,offset+curCount):
				self.clauses.append([-p,self.cellColor(r,y)])
			self.clauses.append([-p,-self.cellColor(r,offset+curCount)])
			self.clauses.append([-p,self.encodeColMulti(r,offset+curCount+1,counts[1:])])
		else:
			mainC = [-p]
			for pos in range(offset, self.height-curCount-otherCounts-minGaps+1):
				curP = self.getVar()
				mainC.append(curP)
				for y in range(offset,pos+curCount):
					if y < pos:
						self.clauses.append([-curP, -self.cellColor(r,y)])
					else:
						self.clauses.append([-curP, self.cellColor(r,y)])
				self.clauses.append([-curP, -self.cellColor(r,pos+curCount)])
				self.clauses.append([-curP, self.encodeColMulti(r,pos+curCount+1,counts[1:])])
			self.clauses.append(mainC)
		return p

	def encodeRow(self, r, nums):
		self.clauses.append([self.encodeRowMulti(r,0,nums)])
	
	def encodeCol(self, r, nums):
		self.clauses.append([self.encodeColMulti(r,0,nums)])

	
	def encode(self):
		for r in range(0,self.height):
			self.encodeRow(r, self.rows[r])
		for c in range(0,self.width):
			self.encodeCol(c, self.cols[c])
		self.printCNF()
	
	def printCNF(self):
		print("p cnf %d %d"%(self.offset-1, len(self.clauses)))
		for c in self.clauses:
			for l in c:
				print(l,end=" ")
			print("0")
	
	def decode(self, f):
		satStatus = False
		varAssignments = []
		for l in f:
			if l[0]=="c":
				continue
			elif l[0]=="s":
				if l.strip().split(" ")[1]=="SATISFIABLE":
					satStatus = True
			elif l[0]=="v":
				vars = l.strip().split(" ")[1:]
				for v in vars:
					if v != "0":
						varAssignments.append(int(v))
		if not satStatus:
			print("sol:UNSAT")
			return
		grid = []
		for i in range(0,self.height):
			grid.append([0]*self.width)
		for v in varAssignments:
			if abs(v) < self.width*self.height:
				y = (abs(v)-1) // self.width
				x = (abs(v)-1) % self.width
				assert(y>=0 and y < self.height)
				assert(x>=0 and x < self.width)
				if v > 0:
					grid[y][x] = 1
				else:
					grid[y][x] = 0
		print("sol:",end="")
		for row in grid:
			for cell in row:
				if cell==1:
					#print("▓",end="")
					print("1",end="")
				else:
					#print(" ",end="")
					print("0",end="")
			#print("")
			print(";",end="")
		print("")
