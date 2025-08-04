use std::{
    fmt,
    io::{self, BufRead, BufReader, Read},
};

pub enum ParseError {
    StreamEndedUnexpectedly,
    ReadError(io::Error),
    ParsingError { line: u32, msg: String },
}

impl fmt::Display for ParseError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            ParseError::StreamEndedUnexpectedly => {
                writeln!(f, "Input Stream ended unexpectedly.")
            }
            ParseError::ReadError(e) => writeln!(f, "IO Error: {}", e),
            ParseError::ParsingError { line, msg } => {
                writeln!(f, "In line {}, {}", line, msg)
            }
        }
    }
}

struct ColParser<R> {
    stream: BufReader<R>,
    buf: String,
    #[allow(unused)]
    nodes: u32,
    edges: u32,
    line: u32,
    parsed_edges: u32,
}

pub struct InputData {
    pub edges: u32,
    pub nodes: u32,
    pub data: Vec<(u32, u32)>,
}

impl<R: Read> ColParser<R> {
    pub fn new(stream: R) -> Result<Self, ParseError> {
        let mut stream = BufReader::new(stream);
        let mut buf = String::new();
        let mut line = 0;

        loop {
            line += 1;
            buf.clear();
            let res = stream.read_line(&mut buf);
            match res {
                Ok(0) => return Err(ParseError::StreamEndedUnexpectedly),
                Err(e) => return Err(ParseError::ReadError(e)),
                _ => {}
            }
            if buf.starts_with("e ") {
                return Err(ParseError::ParsingError {
                    line,
                    msg: format!("Edge before defining size"),
                });
            } else if buf.starts_with("p ") {
                break;
            }
        }

        let split = buf.trim().split(' ').collect::<Vec<_>>();
        let (nodes, edges) = match &split[..] {
            ["p", "edge", nodes, edges] => {
                let nodes = nodes.parse().map_err(|_| ParseError::ParsingError {
                    line,
                    msg: format!(
                        "Number of nodes is not a positive number: '{}' ",
                        nodes
                    ),
                })?;
                let edges = edges.parse().map_err(|_| ParseError::ParsingError {
                    line,
                    msg: format!(
                        "Number of edges is not a positive number: '{}'",
                        edges
                    ),
                })?;
                (nodes, edges)
            }
            _ => {
                return Err(ParseError::ParsingError {
                    line,
                    msg: format!("Invalid metadata format"),
                })
            }
        };

        Ok(ColParser {
            stream,
            buf,
            nodes,
            edges,
            line,
            parsed_edges: 0,
        })
    }
}

pub fn parse<R: Read>(input: R) -> Result<InputData, ParseError> {
    let mut parser = ColParser::new(input)?;
    let mut data = Vec::with_capacity(parser.edges as usize);
    while let Some(edge) = parser.next()? {
        data.push(edge);
    }
    Ok(InputData {
        nodes: parser.nodes,
        edges: parser.edges,
        data,
    })
}

impl<R: Read> ColParser<R> {
    fn next(&mut self) -> Result<Option<(u32, u32)>, ParseError> {
        loop {
            self.line += 1;
            self.buf.clear();
            let res = self.stream.read_line(&mut self.buf);
            match res {
                Ok(0) => {
                    if self.parsed_edges < self.edges {
                        return Err(ParseError::ParsingError {
                            line: self.line,
                            msg: format!("Stream ended before all edges could be read! expected: {}, got: {}", self.edges, self.parsed_edges),
                        });
                    } else {
                        return Ok(None);
                    }
                }
                Err(_) => return Err(ParseError::StreamEndedUnexpectedly),
                _ => {}
            }

            if self.buf.starts_with("e ") {
                let split = &self.buf.trim().split(' ').collect::<Vec<_>>();
                match &split[..] {
                    ["e", from, to] => {
                        if self.parsed_edges > self.edges {
                            return Err(ParseError::ParsingError {
                                line: self.line,
                                msg: format!("Already parsed enough edges!"),
                            });
                        }
                        let from =
                            from.parse().map_err(|_| ParseError::ParsingError {
                                line: self.line,
                                msg: format!(
                                    "Couldn't parse 'from' value '{}'.",
                                    from
                                ),
                            })?;
                        let to =
                            to.parse().map_err(|_| ParseError::ParsingError {
                                line: self.line,
                                msg: format!("Couldn't parse 'to' value '{}'.", to),
                            })?;

                        if from > self.nodes {
                            return Err(ParseError::ParsingError {
                                line: self.line,
                                msg: format!("'from' is '{}' and larger than the expected max node '{}'.", from, self.nodes),
                            });
                        }
                        if to > self.nodes {
                            return Err(ParseError::ParsingError {
                                line: self.line,
                                msg: format!("'to' is '{}' and larger than the expected max node '{}'.", to, self.nodes),
                            });
                        }
                        if from == 0 {
                            return Err(ParseError::ParsingError {
                                line: self.line,
                                msg: format!("'from' can't be 0."),
                            });
                        }
                        if to == 0 {
                            return Err(ParseError::ParsingError {
                                line: self.line,
                                msg: format!("'to' can't be 0."),
                            });
                        }
                        self.parsed_edges += 1;
                        return Ok(Some((from, to)));
                    }
                    _ => panic!(
                        "Invalid Format: {:#} in line {}",
                        self.buf, self.line
                    ),
                }
            }
        }
    }
}
