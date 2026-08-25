# =====================================================================
# modules/vpc/routing.tf
# Route tables + associations for all 3 subnet tiers.
# =====================================================================

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-public-rt"
  })
}

resource "aws_route_table_association" "public" {
  count          = length(aws_subnet.public)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# App-tier route tables (one per AZ if NAT is per-AZ, one shared
# otherwise) route outbound internet traffic through NAT.
resource "aws_route_table" "app" {
  count  = var.single_nat_gateway ? 1 : length(var.app_subnet_cidrs)
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = var.single_nat_gateway ? aws_nat_gateway.this[0].id : aws_nat_gateway.this[count.index].id
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-app-rt-${count.index}"
  })
}

resource "aws_route_table_association" "app" {
  count          = length(aws_subnet.app)
  subnet_id      = aws_subnet.app[count.index].id
  route_table_id = var.single_nat_gateway ? aws_route_table.app[0].id : aws_route_table.app[count.index].id
}

# DB-tier subnets have NO route to the internet at all (no NAT route) -
# RDS reaches nothing outbound except through VPC endpoints if added
# later. Still needs a route table (with only the implicit local
# route) so it's explicitly associated rather than falling back to the
# VPC's main route table.
resource "aws_route_table" "db" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-db-rt"
  })
}

resource "aws_route_table_association" "db" {
  count          = length(aws_subnet.db)
  subnet_id      = aws_subnet.db[count.index].id
  route_table_id = aws_route_table.db.id
}
