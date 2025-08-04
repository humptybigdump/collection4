#!/usr/bin/env python
# -*- coding: utf-8 -*-

"""
    author: Lukas Kinder
    email: lukas.kinder@kit.edu
    created: 08.2024
"""

from heapq import heappush, heappop
from collections import deque
import networkx as nx
import matplotlib.pyplot as plt

class Node:
    def __init__(self, name, heuristic=0, is_start=False, is_goal=False):
        self.name = name
        self.heuristic = heuristic
        self.edges = []
        self.is_start = is_start
        self.is_goal = is_goal
        self.discovert_through = None

    def __repr__(self):
        return self.name


class State:
    def __init__(self,node,cost,parent_state):
        self.node = node
        self.cost = cost
        self.parent_state = parent_state

    def get_path(self):
        path = []
        current_state = self

        while not current_state.node.is_start:
            path.append(current_state.node)
            current_state = current_state.parent_state

        path.append(current_state.node)
        path.reverse()  # Reverse the path to go from start to goal
        return path
    
    def __lt__(self,_):
        return self

class Edge:
    def __init__(self, node1, node2, weight):
        self.node1 = node1
        self.node2 = node2
        self.weight = weight


class Maze:

    def __init__(self):
        self.nodes = {}

    def show(self, path=None):
        G = nx.Graph()

        # Add nodes
        for node in self.nodes.values():
            G.add_node(node.name)

        # Add edges with weights
        for node in self.nodes.values():
            for edge in node.edges:
                if not G.has_edge(edge.node1.name, edge.node2.name):
                    if int(edge.weight) == edge.weight:
                        G.add_edge(edge.node1.name, edge.node2.name, weight=int(edge.weight))
                    else:
                        G.add_edge(edge.node1.name, edge.node2.name, weight=edge.weight)

        # Use spring layout with increased spacing
        pos = nx.spring_layout(G, k=1.5,threshold = 1e-5, seed =42, iterations=500)

        plt.figure(figsize=(12, 10))
        nx.draw(G, pos, with_labels=True, node_color='lightblue', node_size=1500,
                font_size=10, font_weight='bold', edge_color='gray', linewidths=1, width=2)

        edge_labels = nx.get_edge_attributes(G, 'weight')
        nx.draw_networkx_edge_labels(G, pos, edge_labels=edge_labels, font_color='black')

        # Highlight start and goal nodes
        nx.draw_networkx_nodes(G, pos, nodelist=[self.start_node.name], node_color='green', node_size=2000)
        nx.draw_networkx_nodes(G, pos, nodelist=[self.goal_node.name], node_color='red', node_size=2000)

        # Annotate nodes with their names and heuristic values
        node_labels = {node.name: f'\n\nh={node.heuristic}' for node in self.nodes.values()}
        nx.draw_networkx_labels(G, pos, labels=node_labels, font_size=8, font_color='black')

        # Draw the search tree
        tree_edges = []
        for node in self.nodes.values():
            if node.discovert_through:
                tree_edges.append((node.discovert_through.name, node.name))

        nx.draw_networkx_edges(G, pos, edgelist=tree_edges, edge_color='orange', width=2, style='dashed')

        if path:
            # Convert path nodes to edges
            path_edges = [(path[i].name, path[i + 1].name) for i in range(len(path) - 1)]

            # Draw path edges
            nx.draw_networkx_edges(G, pos, edgelist=path_edges, edge_color='blue', width=4, style='solid')

            # Redraw edge labels to ensure they are not obstructed
            nx.draw_networkx_edge_labels(G, pos, edge_labels=edge_labels, font_color='black')

        plt.title("Maze Visualization")
        plt.axis("off")
        plt.show()

    def read_maze(self, filename):
        """
        Reads a maze from a file and initializes nodes and edges.
        """
        with open(filename, 'r') as file:
            lines = file.readlines()
            mode = None

            for line in lines:
                line = line.strip()
                if line.startswith("# Nodes:"):
                    mode = "nodes"
                elif line.startswith("# Connections:"):
                    mode = "edges"
                elif line.startswith("# Start:"):
                    mode = "start"
                elif line.startswith("# End:"):
                    mode = "end"
                elif line and mode == "nodes":
                    name, heuristic = line.split()
                    self.nodes[name] = Node(name, float(heuristic))
                elif line and mode == "edges":
                    node1, node2, weight = line.split()
                    self.nodes[node1].edges.append(Edge(self.nodes[node1], self.nodes[node2], float(weight)))
                    self.nodes[node2].edges.append(Edge(self.nodes[node2], self.nodes[node1], float(weight)))
                elif line and mode == "start":
                    self.start_node = self.nodes[line]
                    self.start_node.is_start = True
                elif line and mode == "end":
                    self.goal_node = self.nodes[line]
                    self.goal_node.is_goal = True


class Fringe:
    """
    Stores states and can be initialized to behave like a queue, stack, or priority queue.
    """
    def __init__(self, type):
        assert type in ["stack", "queue", "priority"]
        self.type = type
        if type == "stack":
            self.container = []
        elif type == "queue":
            self.container = deque()
        elif type == "priority":
            self.container = []

    def insert(self, state, priority=None):
        if self.type == "stack":
            self.container.append(state)
        elif self.type == "queue":
            self.container.append(state)
        elif self.type == "priority":
            heappush(self.container, (priority, state))

    def get(self):
        if self.type == "stack":
            return self.container.pop()
        elif self.type == "queue":
            return self.container.popleft()
        elif self.type == "priority":
            return heappop(self.container)[1]
    
    def is_empty(self):
        return len(self.container) == 0

def DFS(maze: Maze):
    queue = Fringe("stack")

    node = maze.start_node
    state = State(node = node,cost = 0, parent_state = None)
    queue.insert(state)

    visited = []

    while not state.node.is_goal:

        state: State = queue.get()
        node: Node = state.node
        if node in visited:
            continue
        visited.append(node)

        if not node.is_start:
            node.discovert_through = state.parent_state.node

        for edge in node.edges:
            other_node: Node = edge.node2
            new_state = State(other_node, cost = state.cost + edge.weight, parent_state=state)
            queue.insert(new_state)

    return state.get_path(), state.cost

def BFS(maze: Maze):
    queue = Fringe("queue")

    node = maze.start_node
    state = State(node = node,cost = 0, parent_state = None)
    queue.insert(state)

    visited = []

    while not state.node.is_goal:

        state: State = queue.get()
        node: Node = state.node
        if node in visited:
            continue
        visited.append(node)

        if not node.is_start:
            node.discovert_through = state.parent_state.node

        for edge in node.edges:
            other_node: Node = edge.node2
            new_state = State(other_node, cost = state.cost + edge.weight, parent_state=state)
            queue.insert(new_state)

    return state.get_path(), state.cost

def Greedy(maze: Maze):
    queue = Fringe("priority")

    node = maze.start_node
    state = State(node = node,cost = 0, parent_state = None)
    queue.insert(state)

    visited = []

    while not state.node.is_goal:

        state: State = queue.get()
        node: Node = state.node
        if node in visited:
            continue
        visited.append(node)

        if not node.is_start:
            node.discovert_through = state.parent_state.node

        for edge in node.edges:
            other_node: Node = edge.node2
            new_state = State(other_node, cost = state.cost + edge.weight, parent_state=state)
            priority = other_node.heuristic
            queue.insert(new_state,priority)

    return state.get_path(), state.cost

def UCS(maze: Maze):
    queue = Fringe("priority")

    node = maze.start_node
    state = State(node = node,cost = 0, parent_state = None)
    queue.insert(state)

    visited = []

    while not state.node.is_goal:

        state: State = queue.get()
        node: Node = state.node
        if node in visited:
            continue
        visited.append(node)

        if not node.is_start:
            node.discovert_through = state.parent_state.node

        for edge in node.edges:
            other_node: Node = edge.node2
            new_state = State(other_node, cost = state.cost + edge.weight, parent_state=state)
            priority = new_state.cost
            queue.insert(new_state,priority)

    return state.get_path(), state.cost

def AStar(maze: Maze):
    queue = Fringe("priority")

    node = maze.start_node
    state = State(node = node,cost = 0, parent_state = None)
    queue.insert(state)

    visited = []

    while not state.node.is_goal:

        state: State = queue.get()
        node: Node = state.node
        if node in visited:
            continue
        visited.append(node)

        if not node.is_start:
            node.discovert_through = state.parent_state.node

        for edge in node.edges:
            other_node: Node = edge.node2
            new_state = State(other_node, cost = state.cost + edge.weight, parent_state=state)
            priority = other_node.heuristic + new_state.cost
            queue.insert(new_state,priority)

    return state.get_path(), state.cost

def IDS(maze: Maze):
    for depth in range(100):
        queue = Fringe("stack")

        node = maze.start_node
        state = State(node = node,cost = 0, parent_state = None)
        queue.insert(state)

        visited = dict() # marks for each node if it was visited and the cost with which it was visited

        while not state.node.is_goal and not queue.is_empty():

            state: State = queue.get()
            node: Node = state.node

            if len(state.get_path()) > depth:
                continue

            if node in visited.keys() and visited[node] < state.cost:
                continue
            visited[node] = state.cost

            if not node.is_start:
                node.discovert_through = state.parent_state.node

            for edge in node.edges:
                other_node: Node = edge.node2
                new_state = State(other_node, cost = state.cost + edge.weight, parent_state=state)
                queue.insert(new_state)
        if state.node.is_goal:
            break

    return state.get_path(), state.cost

def main():
    import sys
    # get search algorithm and path for maze from command line arguments
    search_algo = sys.argv[1].upper()  # e.g., 'BFS'
    maze_file = sys.argv[2]  # e.g., 'simple.maze'

    # read maze
    maze = Maze()
    maze.read_maze(maze_file)

    # select and run the search algorithm
    if search_algo == "BFS":
        path, cost = BFS(maze)
    elif search_algo == "DFS":
        path, cost = DFS(maze)
    elif search_algo == "UCS":
        path, cost = UCS(maze)
    elif search_algo == "GREEDY":
        path, cost = Greedy(maze)
    elif search_algo == "ASTAR":
        path, cost = AStar(maze)
    elif search_algo == "IDS":
        path, cost = IDS(maze)
    else:
        print(f"Unknown search algorithm: {search_algo}")
        return

    # print the path
    print(f"Path found with cost {cost}:")
    for edge in path:
        print(edge)

    maze.show(path)

if __name__ == "__main__":
    main()